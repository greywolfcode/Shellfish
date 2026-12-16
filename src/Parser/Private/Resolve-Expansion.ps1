<#
.SYNOPSIS
    Function for parsing expansions
#>

function Resolve-Expansion
{
    param (
        [PSCustomObject]$State,
        [Token]$CommandToken, #the main parser loop has already gotten the command's token
        [ErrorHandler]$ErrorHandler 
    )

    #command expansion
    if (Test-NextNode -State $State -Type LeftRoundBracket)
    {

    }
    
    #dereference operator
    elseif (Test-NextNode -State $State -Type String)
    {
        $VariableName = Get-PreviousNode -State $State

        return [VariableExpansion]::new($VariableName)
    }

    #variable expansion
    elseif (Test-NextNode -State $State -Type String)
    {
        $VariableName = Get-PreviousNode -State $State

        return [VariableExpansion]::new($VariableName)
    }

    #invalid
    else
    {
        $CurrentToken = Get-NextNode -State $State

        $ErrorHandler.ReportError($CurrentToken, "Invalid variable name `"$(CurrentToken.Type)`"")
        return $null
    }
}