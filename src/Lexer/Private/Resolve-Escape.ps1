<#
.SYNOPSIS
    Function for lexing escape codes
#>

using module ..\..\ErrorHandler\ErrorHandler.psd1
using module ..\..\DataStorage\DataStorage.psd1

function Resolve-Escape
{
    param (
        [PSCustomObject]$State,
        [string]$File,
        [string]$FileName,
        [ErrorHandler]$ErrorHandler 
    )

    while (($State.Index -le $File.Length))
    {

        <#----Escaping newlines----#>

        if ((Test-NextToken -State $State -File $File -Char '`n'))
        {
            return $null
        }

        # this allows escaping crlf newlines suing backslashes. 
        # the actual fish shell does not do this, but as this
        # project is made to be used with Windows, and typing
        # a carrige return is quite rare, it seems better to 
        # allow escaping it for Windows compatability 
        elseif (Test-NextToken -State $State -File $File -Char '`r')
        {
            #don't actually need the output, just need to remove the newline if it is crlf
            Test-NextToken -State $State -File $File -Char '`n'
            return $null
        }

        <#----Escape charachters that just return the next charachter----#>

        elseif ((Test-NextToken -State $State -File $File -Char '$') -or
                (Test-NextToken -State $State -File $File -Char '\') -or
                (Test-NextToken -State $State -File $File -Char '*') -or
                (Test-NextToken -State $State -File $File -Char '?') -or
                (Test-NextToken -State $State -File $File -Char '~') -or
                (Test-NextToken -State $State -File $File -Char '#') -or
                (Test-NextToken -State $State -File $File -Char '(') -or
                (Test-NextToken -State $State -File $File -Char ')') -or
                (Test-NextToken -State $State -File $File -Char '[') -or
                (Test-NextToken -State $State -File $File -Char ']') -or
                (Test-NextToken -State $State -File $File -Char '{') -or
                (Test-NextToken -State $State -File $File -Char '}') -or
                (Test-NextToken -State $State -File $File -Char '<') -or
                (Test-NextToken -State $State -File $File -Char '>') -or
                (Test-NextToken -State $State -File $File -Char '&') -or
                (Test-NextToken -State $State -File $File -Char '|') -or
                (Test-NextToken -State $State -File $File -Char ';') -or
                (Test-NextToken -State $State -File $File -Char '"') -or
                (Test-NextToken -State $State -File $File -Char "'"))
        {
            return Get-PreviousToken -State $State -File $File
        }

        <#----Single charachter escape charachters that return a different characher----#>

        elseif (Test-NextToken -State $State -File $File -Char 'a')
        {
            return "`a"
        }
        elseif (Test-NextToken -State $State -File $File -Char 'e')
        {
            return "`e"
        }
        elseif (Test-NextToken -State $State -File $File -Char 'f')
        {
            return "`f"
        }
        elseif (Test-NextToken -State $State -File $File -Char 'n')
        {
            return "`n"
        }
        elseif (Test-NextToken -State $State -File $File -Char 'r')
        {
            return "`r"
        }
        elseif (Test-NextToken -State $State -File $File -Char 't')
        {
            return "`t"
        }
        elseif (Test-NextToken -State $State -File $File -Char 'v')
        {
            return "`v"
        }

        <#----Multi charachter escape charachters that return a different charachter----#>

       
        elseif ((Test-NextToken -State $State -File $File -Char 'x') -or  #\xHH
                (Test-NextToken -State $State -File $File -Char 'X'))
        {
            $Chars = @()

            foreach ($i in 0..1)
            {
                $Char = Get-NextToken -State $State -File $File
                if ((Test-NextToken -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-NextToken -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-NextToken -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-NextToken -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Hex -String $Char))
                {
                    $ErrorHandler.ReportError($File, $FileName, $State.Index, "Invalid escape code")
                    return $null
                }

                $Chars += $Char
            }

            $HexString = -join $Chars #merge numbers into single string

            #use .net functions to covnert to byte array, then to string
            return [System.Text.Encoding]::UTF8.GetString([Convert]::FromHexString($HexString))
        }
         elseif ((Test-NextToken -State $State -File $File -Char '0') -or  #\ooo
                (Test-NextToken -State $State -File $File -Char '1'))
        {

            $Chars = @()
            $Chars += (Get-PreviousToken -State $State -File $File)
            foreach ($i in 0..1) #first value already added to array, so only 2 times
            {
                $Char = Get-NextToken -State $State -File $File   

                if ((Test-NextToken -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-NextToken -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-NextToken -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-NextToken -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Octal -String $Char))
                {
                    $ErrorHandler.ReportError($File, $FileName, $State.Index, "Invalid escape code")
                    return $null
                }

                $Chars += $Char
            }

            $OctalString = -join $Chars #merge numbers into single string

            #use .net functions to covnert to byte and cast to byte array, then to string
            return [System.Text.Encoding]::UTF8.GetString([byte[]][Convert]::ToByte($OctalString, 8))
        }
        elseif ((Test-NextToken -State $State -File $File -Char 'u')) #\uXXXX
        {
            $Chars = @()
            foreach ($i in 0..3)
            {
                $Char = Get-NextToken -State $State -File $File

                if ((Test-NextToken -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-NextToken -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-NextToken -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-NextToken -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Hex -String $Char))
                {
                    $ErrorHandler.ReportError($File, $FileName, $State.Index, "Invalid escape code")
                    return $null
                }

                $Chars += $Char
            }

            $HexString = -join $Chars #merge numbers into single string

            #use .net functions to covnert to byte and cast to byte array, then to string
            return [System.Text.Encoding]::UTF8.GetString([Convert]::FromHexString($HexString))
        }
        elseif ((Test-NextToken -State $State -File $File -Char 'U')) #\uXXXXXXXX
        {
            $Chars = @()
            foreach ($i in 0..7)
            {
                $Char = Get-NextToken -State $State -File $File
                

                if ((Test-NextToken -State $State -File $File -Char '`n'))
                {
                    break
                }
                elseif (Test-NextToken -State $State -File $File -Char '`r')
                {
                    #don't actually need the output, just need to remove the newline if it is crlf
                    Test-NextToken -State $State -File $File -Char '`n'
                    break
                }
                elseif ((Test-NextToken -State $State -File $File -Char ' '))
                {
                    break
                }
                elseif (-not (Test-Hex -String $Char))
                {
                    $ErrorHandler.ReportError($File, $FileName, $State.Index, "Invalid escape code")
                    return $null
                }

                $Chars += $Char
            }

            $HexString = -join $Chars #merge numbers into single string

            #use .net functions to convert to 32 bti integer, then to string using UTF-32
            return [System.Char]::ConvertFromUtf32([Convert]::ToInt32($HexString, 16))
        }
        elseif ((Test-NextToken -State $State -File $File -Char 'c')) #\cX
        {
            $Char = Get-NextToken -State $State -File $File
            
            #switch statment is case insensative, so lowercase is fine
            switch ($Char)
            {
                '@' {return '`u{00}'}
                'a' {return '`u{01}'}
                'b' {return '`u{02}'}
                'c' {return '`u{03}'}
                'd' {return '`u{04}'}
                'e' {return '`u{05}'}
                'f' {return '`u{06}'}
                'g' {return '`u{07}'}
                'h' {return '`u{08}'}
                'i' {return '`u{09}'}
                'j' {return '`u{0A}'}
                'k' {return '`u{0B}'}
                'l' {return '`u{0C}'}
                'm' {return '`u{0D}'}
                'n' {return '`u{0E}'}
                'o' {return '`u{0F}'}
                'p' {return '`u{10}'}
                'q' {return '`u{11}'}
                'r' {return '`u{12}'}
                's' {return '`u{13}'}
                't' {return '`u{14}'}
                'u' {return '`u{15}'}
                'v' {return '`u{16}'}
                'w' {return '`u{17}'}
                'x' {return '`u{18}'}
                'y' {return '`u{19}'}
                'z' {return '`u{1A}'}
                '[' {return '`u{1B}'}
                '\' {return '`u{1C}'}
                ']' {return '`u{1D}'}
                '^' {return '`u{1E}'}
                '_' {return '`u{1F}'}

                default {
                    $ErrorHandler.ReportError($File, $FileName, $State.Index, "Invalid escape code")
                    return $null
                }
            }
        }
    }
    return $null #not a valid escape code
}