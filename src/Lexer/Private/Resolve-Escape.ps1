<#
.SYNOPSIS
    Function for lexing escape codes
#>

Import-Module "$PSScriptRoot\..\..\DataStorage\DataStorage.psd1"

function Resolve-Escape
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    while (($State.Index -le $File.Length))
    {

        <#----Escaping newlines----#>

        if ((Test-Next -State $State -File $File -Char '`n'))
        {
            return $null
        }

        # this allows escaping crlf newlines suing backslashes. 
        # the actual fish shell does not do this, but as this
        # project is made to be used with Windows, and typing
        # a carrige return is quite rare, it seems better to 
        # allow escaping it for Windows compatability 
        elseif (Test-Next -State $State -File $File -Char '`r')
        {
            #don't actually need the output, just need to remove the newline if it is crlf
            Test-Next -State $State -File $File -Char '`n'
            return $null
        }

        <#----Escape charachters that just return the next charachter----#>

        elseif ((Test-Next -State $State -File $File -Char '$') -or
                (Test-Next -State $State -File $File -Char '\') -or
                (Test-Next -State $State -File $File -Char '*') -or
                (Test-Next -State $State -File $File -Char '?') -or
                (Test-Next -State $State -File $File -Char '~') -or
                (Test-Next -State $State -File $File -Char '#') -or
                (Test-Next -State $State -File $File -Char '(') -or
                (Test-Next -State $State -File $File -Char ')') -or
                (Test-Next -State $State -File $File -Char '[') -or
                (Test-Next -State $State -File $File -Char ']') -or
                (Test-Next -State $State -File $File -Char '{') -or
                (Test-Next -State $State -File $File -Char '}') -or
                (Test-Next -State $State -File $File -Char '<') -or
                (Test-Next -State $State -File $File -Char '>') -or
                (Test-Next -State $State -File $File -Char '&') -or
                (Test-Next -State $State -File $File -Char '|') -or
                (Test-Next -State $State -File $File -Char ';') -or
                (Test-Next -State $State -File $File -Char '"') -or
                (Test-Next -State $State -File $File -Char "'"))
        {
            return Get-Current -State $State -File $File
        }

        <#----Single charachter escape charachters that return a different characher----#>

        elseif (Test-Next -State $State -File $File -Char 'a')
        {
            return "`a"
        }
        elseif (Test-Next -State $State -File $File -Char 'e')
        {
            return "`e"
        }
        elseif (Test-Next -State $State -File $File -Char 'f')
        {
            return "`f"
        }
        elseif (Test-Next -State $State -File $File -Char 'n')
        {
            return "`n"
        }
        elseif (Test-Next -State $State -File $File -Char 'r')
        {
            return "`r"
        }
        elseif (Test-Next -State $State -File $File -Char 't')
        {
            return "`t"
        }
        elseif (Test-Next -State $State -File $File -Char 'v')
        {
            return "`v"
        }

        <#----Multi charachter escape charachters that return a different charachter----#>

       
        elseif ((Test-Next -State $State -File $File -Char 'x') -or  #\xHH
                (Test-Next -State $State -File $File -Char 'X'))
        {
            $Chars = @()

            foreach ($i in 0..1)
            {
                $Char = Get-Next -State $State -File $File
                if ((Test-Next -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-Next -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-Next -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-Next -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Hex -String $Char))
                {
                    #TODO throw error for invalid escape code
                    return $null
                }

                $Chars += $Char
            }

            $HexString = -join $Chars #merge numbers into single string

            #use .net functions to covnert to byte array, then to string
            return [System.Text.Encoding]::UTF8.GetString([Convert]::FromHexString($HexString))
        }
         elseif ((Test-Next -State $State -File $File -Char '0') -or  #\ooo
                (Test-Next -State $State -File $File -Char '1'))
        {

            $Chars = @()
            $Chars += (Get-Previous -State $State -File $File)
            foreach ($i in 0..1) #first value already added to array, so only 2 times
            {
                $Char = Get-Next -State $State -File $File   

                if ((Test-Next -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-Next -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-Next -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-Next -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Octal -String $Char))
                {
                    #TODO throw error for invalid escape code
                    return $null
                }

                $Chars += $Char
            }

            $OctalString = -join $Chars #merge numbers into single string

            #use .net functions to covnert to byte and cast to byte array, then to string
            return [System.Text.Encoding]::UTF8.GetString([byte[]][Convert]::ToByte($OctalString, 8))
        }

    }

    return $null #not a valid escape code
}