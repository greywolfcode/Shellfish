<#
.SYNOPSIS
    Function for parsing commands
#>

function Resolve-Command
{
    param (
        [PSCustomObject]$State,
        [Token]$CommandToken, #the main parser loop has already gotten the command's token
        [ErrorHandler]$ErrorHandler 
    )

    if ($CommandToken.Type -eq "DoubleQuoteString")
    {
        $CommandName =  Resolve-DoubleQuoteString -State $State -Token $CommandToken -ErrorHandler $ErrorHandler
    }
    else 
    {
        $CommandName = $CommandToken.Lexeme    
    }

    $Flags = [System.Collections.Generic.List[string]]::new()

    while ($State.Index -lt $State.Tokens.Count)
    {
        $CurrentToken = Get-NextNode -State $State
        if (($CurrentToken.Type -eq [TokenType]::SemiColon) -or ($CurrentToken.Type -eq [TokenType]::NewLine) -or ($CurrentToken.Type -eq [TokenType]::RightRoundBracket))
        {
            break
        }
        
        switch ($CurrentToken.Type)
        {
            String {
                $Flags.Add($CurrentToken.Lexeme)
            }
            SingleQuoteString {
                $Flags.Add($CurrentToken.Lexeme)
            }
            DoubleQuoteString {
                $StringData = Resolve-DoubleQuoteString -State $State -Token $CurrentToken -ErrorHandler $ErrorHandler
                $Flags.Add($StringData)
            }
            DollarSign {
                return Resolve-Expansion -State $State -ErrorHandler $ErrorHandler
            }
            Tilde {
                if (Test-NextNode -State $State -Type String)
                {
                    $Token = Get-PreviousNode -State $State 
                    $Flag = "$HOME$($Token.Lexeme)"
                }
                elseif (Test-NextNode -State $State -Type SingleQuoteString)
                {
                    $Token = Get-PreviousNode -State $State 
                    $Flag = "$HOME$($Token.Lexeme)"
                }
                elseif (Test-NextNode -State $State -Type DoubleQuoteString)
                {
                    $Token = Get-PreviousNode -State $State 
                    $Flag = "$HOME$(Resolve-DoubleQuoteString -State $State -Token $CurrentToken -ErrorHandler $ErrorHandler)"
                }

                $Flags.Add($Flag)
            }
        }
    }

    $Command = [Command]::new($CommandToken, $CommandName, $Flags.ToArray())

    #check for following and/or
    if ($State.Index -lt $State.Tokens.Count)
    {
        if (Test-NextNode -State $State -Type And)
        {
            return Resolve-And -State $State -CommandOne $Command -ErrorHandler  $ErrorHandler 
        }
        elseif (Test-NextNode -State $State -Type Or)
        {
            return Resolve-Or -State $State -CommandOne $Command -ErrorHandler  $ErrorHandler
        }
        else 
        {
            return $Command #not an error, because the command has already ended with newline/semicolon
        }
    }
    else 
    {
        return $Command
    }
}