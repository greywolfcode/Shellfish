<#
.SYNOPSIS
    Function for parsing round brackets
#>

function Resolve-RoundBrackets
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler 
    )

    #left bracket already found by caller

    $Commands = [System.Collections.Generic.List[object]]::new()

    while (-not ((Test-NextNode -State $State -Type RightRoundBracket) -or ((Get-PreviousNode -State $State).Type -eq [TokenType]::RightRoundBracket)))
    {
        $CurrentToken = Get-NextNode -State $State
        $Node = Get-Node -State $State -Token $CurrentToken -ErrorHandler $ErrorHandler

        $Commands.Add($Node)
    }

    return $Commands
}
