<#
.SYNOPSIS
    Function for parsing and commands
#>

function Resolve-And
{
    param (
        [PSCustomObject]$State,
        [Command]$CommandOne,
        [ErrorHandler]$ErrorHandler 
    )

    if ($State.Index -ge $State.Tokens.Count)
    {
        $ErrorHandler.ReportError($CommandOne.Token, "Expected command, but found end of statement")
        return
    }

    $CurrentToken = Get-NextNode -State $State
    switch ($CurrentToken.Type)
    {
        String {
            $CommandTwo = Resolve-Command -State $State -CommandToken $CurrentToken
        }
        SingleQuoteString {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
        DoubleQuoteString {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
        default {
            $ErrorHandler.ReportError($CommandOne.Token, "Expected command, but found token `"$($CurrentToken.Lexeme)`"")
        }
    }

    $Command = [AndCommand]::new($CommandOne, $CommandTwo)
    return $Command
}