<#
.SYNOPSIS
    Function for parsing expansions
#>

function Resolve-Expansion
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler 
    )

    #command expansion
    if (Test-NextNode -State $State -Type LeftRoundBracket)
    {
        $Expansion = Resolve-RoundBrackets  -State $State -ErrorHandler $ErrorHandler
        $ExpansionObj = [CommandExpansion]::new($Expansion)
        return $ExpansionObj
    }

    #dereference operator
    elseif (Test-NextNode -State $State -Type DollarSign)
    {
        if (-not (Test-NextNode -State $State -Type String))
        {
            $CurrentToken = Get-NextNode -State $State

            $ErrorHandler.ReportError($CurrentToken, "Invalid variable name `"$($CurrentToken.Type)`"")
            return $null
        }

        $Name = Get-PreviousNode -State $State

        return [DereferenceOperator]::new($Name.Lexeme)
    }

    #variable expansion
    elseif (Test-NextNode -State $State -Type String)
    {
        $VariableName = Get-PreviousNode -State $State

        return [VariableExpansion]::new($VariableName.Lexeme)
    }

    #invalid
    else
    {
        $CurrentToken = Get-NextNode -State $State

        $ErrorHandler.ReportError($CurrentToken, "Invalid variable name `"$($CurrentToken.Lexeme)`"")
        return $null
    }
}