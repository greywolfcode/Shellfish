<#
.SYNOPSIS
    Function for parsing while loop
#>

function Resolve-WhileLoop
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler 
    )

    if ($State.Index -ge $State.Tokens.Count)
    {
         $ErrorHandler.ReportError($State.Tokens[-1], "Expected command, but found EOF")
         return $null
    }

    $CurrentToken = Get-NextNode -State $State

    if (($CurrentToken.Type -eq "String") -or ($CurrentToken.Type -eq "SingleQuoteString") -or ($CurrentToken.Type -eq "DoubleQuoteString"))
    {
        #condition is just a normal command in fish
        $Condition = Resolve-Command -State $State -CommandToken $CurrentToken -ErrorHandler  $ErrorHandler
    }
    elseif ($CurrentToken.Type -eq "Not")
    {
        $CommandToken = Get-NextNode -State $State
        $Command = Resolve-Command -State $State -CommandToken $CommandToken -ErrorHandler  $ErrorHandler

        $Condition = [NotCommand]::new($Command)
    }
    else 
    {
        $ErrorHandler.ReportError($CurrentToken, "Expected command, but `"$(CurrentToken.Type)`"")
        return $null
    }

    $Commands = Resolve-Block -State $State -ErrorHandler $ErrorHandler

    $Loop = [WhileLoop]::new($Condition, $Commands)
    return $Loop
}