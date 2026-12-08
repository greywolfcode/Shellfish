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

    $CurrentToken = Get-Next -State $State

    if ($CurrentToken.Type -eq "String")
    {
        #condition is just a normal command in fish
        $Condition = Resolve-Command -State $State -CommandToken $CurrentToken -ErrorHandler  $ErrorHandler
    }
    else 
    {
        $ErrorHandler.ReportError($CurrentToken, "Expected command, but `"$(CurrentToken.Type)`"")
        return $null
    }

    $Commands = [System.Collections.Generic.List[object]]::new()

    while (-not (Test-Next -State $State -Type EndStmt))
    {
        $CurrentToken = Get-Next -State $State
        $Node = Get-Node -State $State -Token $CurrentToken -ErrorHandler $ErrorHandler

        $Commands.Add($Node)
    }

    $Loop = [WhileLoop]::new($Condition, $Commands)
    return $Loop
}