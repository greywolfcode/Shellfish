<#
.SYNOPSIS
    Lexer for Fish language
#>

. "$PSScriptRoot\Private\Resolve-SingleQuotes.ps1"
. "$PSScriptRoot\Private\Resolve-DoubleQuotes.ps1"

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

    $Lines = $File -split "`n"

    foreach ($Line in $Lines)
    {   
        $State.Index = 0 #parsing line by line, so index needs to reset
        while ($State.Index -le $Line.Length)
        {
            $CurrentChar = Get-Next -State $State -Line $Line
            
            switch  -CaseSensitive ($CurrentChar) 
            {
                '#' {$State.Index = $Line.Length}
                '&' {
                    if (Test-Next -State $State -Line $Line -Char '&') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '&&' -Type And
                    } 
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '&' -Type Ampersand
                    }
                }
                '|' {
                    if (Test-Next -State $State -Line $Line -Char '|') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '||' -Type Or
                    } 
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '|' -Type Pipe
                    }
                }
                '*' {
                    if (Test-Next -State $State -Line $Line -Char '*') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '**' -Type DoubleAsterisk
                    } 
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '*' -Type Asterisk
                    }
                }
                '>' {
                    if (Test-Next -State $State -Line $Line -Char '>') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '>>' -Type AppendStdOut
                    } 
                    elseif (Test-Next -State $State -Line $Line -Char '?') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '>?' -Type NoClobberWrite 
                    } 
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '>' -Type Write
                    }
                }
                '<' {
                    if (Test-Next -State $State -Line $Line -Char '?') 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '<?' -Type ReadOrNull 
                    } 
                    else 
                    {
                        Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '<' -Type Read
                    }
                }
                '$' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '$' -Type DollarSign
                }
                '(' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '(' -Type LeftRoundBracket
                }
                ')' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme ')' -Type RightRoundBracket
                }
                '[' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '[' -Type LeftSquareBracket
                }
                ']' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme ']' -Type RightSquareBracket
                }
                '{' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '{' -Type LeftCurlyBracket
                }
                '}' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '}' -Type RightCurlyBracket
                }
                ';' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme ';' -Type SemiColon
                }
                '~' {
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme '~' -Type Tilde
                }
                "'" {
                    $Location = $State.Index
                    $String = Resolve-SingleQuotes -State $State -Line $Line
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme $String -Location $Location -Type SingleQuoteString
                }
                '"' {
                    $Location = $State.Index
                    $String = Resolve-DoubleQuotes -State $State -Line $Line
                    Add-Token -State $State -FileName $FileName -Line $Line -Lexeme $String -Location $Location -Type DoubleQuoteString
                }
                default {} #TODO Throw Error
            }
        }
    }

    return $State.Tokens
}

function Get-Next
{
    param (
        [PSCustomObject]$State,
        [string]$Line
    )

    $State.Index += 1
    return $Line[($State.Index - 1)]
}
function Test-Next
{
    param (
        [PSCustomObject]$State,
        [string]$Line,
        [string]$Char
    )

    if ($Line[($State.Index)] -eq $Char)
    {
        $State.Index += 1
        return $true
    }
    return $false
}
function Add-Token
{
    param (
        [PSCustomObject]$State,
        [string]$FileName,
        [string]$Line,
        [string]$Lexeme,
        [int]$Location=-1, #only tokens like strings need to do their own calculation, so use -1 as flag
        [TokenType]$Type
    )

    if ($Location -eq -1)
    {
        $Location = $State.Index - $Lexeme.Length
    }

    $Token = [Token]::new($Lexeme, $FileName, $Line, $Location, $Type)

    $State.Tokens.Add($Token)
}