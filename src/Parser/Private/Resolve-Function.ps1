<#
.SYNOPSIS
    Function for parsing function declerations
#>

function Resolve-Function
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler 
    )

    
    $Name = Get-NextNode -State $State

    if ($Name.Type -ne "String")
    {
        $ErrorHandler.ReportError($Name, "Token `"$($Name.Lexeme)`" is an invalid function name")
        return $null
    }

    $Commands = Resolve-Block -State $State -ErrorHandler $ErrorHandler

    return [FunctionDclr]::new($Name.Lexeme, $Commands)
}