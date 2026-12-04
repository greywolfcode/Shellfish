<#
.SYNOPSIS
    Parser for Fish language
#>

using module ..\DataStorage\DataStorage.psd1
using module ..\ErrorHandler\ErrorHandler.psd1

. "$PSScriptRoot\Private\Resolve-Command.ps1"

function Get-AST
{
    param (
        [System.Collections.Generic.List[Token]]$Tokens,
        [string]$FileName,
        [ErrorHandler]$ErrorHandler 
    )

    $State = [PSCustomObject]@{
        Index = 0
        Tokens = $Tokens
        AST = [System.Collections.Generic.List[object]]::new() #generic type so it can store many different syntax sections
    }

    while ($State.Index -lt $State.Tokens.Count)
    {
        $CurrentToken = Get-Next -State $State

        switch ($CurrentToken.Type)
        {
            String {
                Resolve-Command -State $State -CommandToken $CurrentToken
            }
        }
    }

    return $State.AST
}

function Get-Next
{
    param (
        [PSCustomObject]$State
    )

    $State.Index += 1
    return $State.Tokens[($State.Index - 1)]
}
function Add-Node
{
    param (
        [PSCustomObject]$State,
        [System.Object]$Object
    )

    $State.AST.Add($Object)
}