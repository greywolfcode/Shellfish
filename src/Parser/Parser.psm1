<#
.SYNOPSIS
    Parser for Fish language
#>

using module ..\DataStorage\DataStorage.psd1
using module ..\ErrorHandler\ErrorHandler.psd1

function Get-AST
{
    param (
        [System.Collections.Generic.List[Token]]$Tokens,
        [string]$FileName,
        [ErrorHandler]$ErrorHandler 
    )

    $State = [PSCustomObject]@{
        Index = 0
        Tokens = [System.Collections.Generic.List[Token]]::new()
        AST = [System.Collections.Generic.List[object]]::new() #generic type so it can store many different syntax sections
    }

    while ($State.Index -lt $State.Tokens.Length)
    {
        $State.Index++ #temporary, will be replaced with Parser code later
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