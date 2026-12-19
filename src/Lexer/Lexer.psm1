<#
.SYNOPSIS
    Lexer for Fish language
#>

using module ..\DataStorage\DataStorage.psd1
using module ..\ErrorHandler\ErrorHandler.psd1

. "$PSScriptRoot\Private\Resolve-SingleQuotes.ps1"
. "$PSScriptRoot\Private\Resolve-DoubleQuotes.ps1"
. "$PSScriptRoot\Private\Resolve-Escape.ps1"


$Keywords = @{
    "function" = "Func"
    "if" = "IfStmt"
    "else" = "ElseStmt"
    "and" = "And" 
    "or" = "Or"
    "not" = "Not" 
    "switch" = "SwitchStmt"
    "case" = "CaseStmt" 
    "while" = "WhileLoop" 
    "for" = "ForLoop" 
    "in" = "InExpr"
    "break" = "BreakStmt"
    "continue" = "ContinueStmt"
    "begin" = "BeginStmt"
    "end" = "EndStmt"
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
    " "
)


function Get-Tokens 
{
    param (
        [string]$File,
        [string]$FileName,
        [ErrorHandler]$ErrorHandler 
    )
    #create state
    $State = [PSCustomObject]@{
        Index = 0
        File = $File
        Tokens = [System.Collections.Generic.List[Token]]::new()
    }

    while ($State.Index -le $File.Length)
    {
        $CurrentChar = Get-NextToken -State $State -File $File
        
        switch  -CaseSensitive ($CurrentChar) 
        {
            '#' {$State.Index = $File.Length}
            '&' {
                if (Test-NextToken -State $State -File $File -Char '&') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '&&' -Type And
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '&' -Type Ampersand
                }
            }
            '|' {
                if (Test-NextToken -State $State -File $File -Char '|') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '||' -Type Or
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '|' -Type Pipe
                }
            }
            '*' {
                if (Test-NextToken -State $State -File $File -Char '*') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '**' -Type DoubleAsterisk
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '*' -Type Asterisk
                }
            }
            '>' {
                if (Test-NextToken -State $State -File $File -Char '>') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>>' -Type AppendStdOut
                } 
                elseif (Test-NextToken -State $State -File $File -Char '?') 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>?' -Type NoClobberWrite 
                } 
                else 
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme '>' -Type Write
                }
            }
            '<' {
                if (Test-NextToken -State $State -File $File -Char '?') 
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
            "`n" {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '~' -Type NewLine
            }
            "`r"{
                if (Test-NextToken -State $State -File $File -Char "`n")
                {
                    Add-Token -State $State -FileName $FileName -File $File -Lexeme "`n" -Type NewLine
                }
            }
            "'" {
                $Location = $State.Index
                $String = Resolve-SingleQuotes -State $State -File $File
                Add-Token -State $State -FileName $FileName -File $File -Lexeme $String -Location $Location -Type SingleQuoteString
            }
            '"' {
                $Location = $State.Index
                $String = Resolve-DoubleQuotes -State $State -File $File -FileName $FileName -ErrorHandler $ErrorHandler
                Add-Token -State $State -FileName $FileName -File $File -Lexeme $String -Location $Location -Type DoubleQuoteString
            }
            '\t' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme '   ' -Type Space
            }
            ' ' {
                Add-Token -State $State -FileName $FileName -File $File -Lexeme ' ' -Type Space
            }
            default {
                $String = [System.Text.StringBuilder]::new()
                $Location = $State.Index

                if ($EndStringChars -contains $CurrentChar)
                {
                    break
                }
                else
                {

                    if ($CurrentChar -eq "\")
                    {
                        $Value = Resolve-Escape -State $State -File $File -FileName $FileName -ErrorHandler $ErrorHandler
    
                        if ($null -ne $Value) #null returned when escape does not create new token (i.e making multiline commands with \)
                        {
                            [void]$String.Append($Value)
                        }
                    }
                    else 
                    {
                        [void]$String.Append($CurrentChar)   
                    }
                    while ($State.Index -le $File.Length)
                    {
                        if ($EndStringChars -contains (Show-NextToken -State $State -File $File))
                        {
                            break
                        }
                        elseif (Test-NextToken -State $State -File $File -Char "\")
                        {
                            $Value = Resolve-Escape -State $State -File $File -FileName $FileName -ErrorHandler $ErrorHandler
    
                            if ($null -ne $Value) #null returned when escape does not create new token (i.e making multiline commands with \)
                            {
                                [void]$String.Append($Value)
                            }
                        }
                        else 
                        {
                           [void] $String.Append((Get-NextToken -State $State -File $File -FileName $FileName))   
                        }
                    }
                }

                #Since this handles escape chars, need to make sure that it doesn't add empty tokens
                $Lexeme = $String.ToString()
                if ($String.Length -gt 0)
                {
                    if ($Keywords.ContainsKey($Lexeme))
                    {
                        Add-Token -State $State -FileName $FileName -File $File -Lexeme $Lexeme -Location $Location -Type $Keywords[$Lexeme]
                    }
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -File $File -Lexeme $Lexeme -Location $Location -Type String
                    }
                }
            }
        }
    }
    return $State.Tokens
}

function Get-NextToken
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    $State.Index += 1
    return $File[($State.Index - 1)]
}
function Show-NextToken
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )
    return $File[($State.Index)]
}
function Test-NextToken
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
function Get-CurrentToken
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    return $File[($State.Index)]
}
function Get-PreviousToken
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