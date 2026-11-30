<#
.SYNOPSIS
    Lexer for Fish language
#>

. "$PSScriptRoot\Private\Resolve-SingleQuotes.ps1"
. "$PSScriptRoot\Private\Resolve-DoubleQuotes.ps1"
. "$PSScriptRoot\Private\Resolve-Escape.ps1"


$Keywords = @{
    "function" = Func
    "if" = IfStmt
    "else" = ElseStmt
    "and" = And 
    "or" = Or
    "not" = Not 
    "switch" = SwitchStmt
    "case" = CaseStmt 
    "while" = WhileStmt 
    "for" = ForStmt 
    "in" = InExpr
    "break" = BreakStmt
    "continue" = ContinueStmt
    "end" = EndStmt
}

$EndStringChars  = @(
    "#"
    "&"
    "|"
    "*"
    "<"
    ">"
    "$"
    "("
    ")"
    "{"
    "}"
    "["
    "]"
    "`n"
    "`r"
    ";"
    "~"
    "'"
    '"'
)


function Get-Tokens 
{
    param (
        [string]$File,
        [string]$FileName
    )
    #create state
    $State = [PSCustomObject]@{
        Index = 0
        File = $File
        Tokens = [System.Collections.Generic.List[Token]]::new()
    }

    while ($State.Index -le $File.Length)
    {
        $CurrentChar = Get-Next -State $State -File $File
        
        switch  -CaseSensitive ($CurrentChar) 
        {
            '#' {$State.Index = $File.Length}
            '&' {
                if (Test-Next -State $State -File $File -Char '&') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '&&' -Type And
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '&' -Type Ampersand
                }
            }
            '|' {
                if (Test-Next -State $State -File $File -Char '|') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '||' -Type Or
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '|' -Type Pipe
                }
            }
            '*' {
                if (Test-Next -State $State -File $File -Char '*') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '**' -Type DoubleAsterisk
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '*' -Type Asterisk
                }
            }
            '>' {
                if (Test-Next -State $State -File $File -Char '>') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>>' -Type AppendStdOut
                } 
                elseif (Test-Next -State $State -File $File -Char '?') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>?' -Type NoClobberWrite 
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>' -Type Write
                }
            }
            '<' {
                if (Test-Next -State $State -File $File -Char '?') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '<?' -Type ReadOrNull 
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '<' -Type Read
                }
            }
            '$' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '$' -Type DollarSign
            }
            '(' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '(' -Type LeftRoundBracket
            }
            ')' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme ')' -Type RightRoundBracket
            }
            '[' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '[' -Type LeftSquareBracket
            }
            ']' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme ']' -Type RightSquareBracket
            }
            '{' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '{' -Type LeftCurlyBracket
            }
            '}' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '}' -Type RightCurlyBracket
            }
            ';' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme ';' -Type SemiColon
            }
            '~' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '~' -Type Tilde
            }
            {$_ -in "`r`n", '`n'} {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '~' -Type Tilde
            }
            "'" {
                $Location = $State.Index
                $String = Resolve-SingleQuotes -State $State -File $File
                Add-Token -State $State -FileName $FileName -File $File -Lexeme $String -Location $Location -Type SingleQuoteString
            }
            '"' {
                $Location = $State.Index
                $String = Resolve-DoubleQuotes -State $State -File $File
                Add-Token -State $State -FileName $FileName -File $File -Lexeme $String -Location $Location -Type DoubleQuoteString
            }
            '\' {
                $Location = $State.Index
                $Value = Resolve-Escape -State $State -File $File

                if ($null -ne $Value) #null returned when escape does not creat new token (i.e making multiline commands with \)
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme $Value -Location $Location -Type String
                }
            }
            default {} #TODO Throw Error
        }
    }

    return $State.Tokens
}

function Get-Next
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    $State.Index += 1
    return $File[($State.Index - 1)]
}
function Test-Next
{
    param (
        [PSCustomObject]$State,
        [string]$File,
        [string]$Char
    )

    if ($File[($State.Index)] -ceq $Char)
    {
        $State.Index += 1
        return $true
    }
    return $false
}
function Get-Current
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    return $File[($State.Index)]
}
function Get-Previous
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    return $File[($State.Index - 1)]
}
function Add-Token
{
    param (
        [PSCustomObject]$State,
        [string]$FileName,
        [string]$File,
        $Lexeme,
        [int]$Location=-1, #only tokens like strings need to do their own calculation, so use -1 as flag
        [TokenType]$Type
    )

    if ($Location -eq -1)
    {
        $Location = $State.Index - $Lexeme.Length
    }

    $Token = [Token]::new($Lexeme, $FileName, $File, $Location, $Type)

    $State.Tokens.Add($Token)
}