<#
.SYNOPSIS
    Parser for Fish language
#>

using module ..\DataStorage\DataStorage.psd1
using module ..\ErrorHandler\ErrorHandler.psd1

. "$PSScriptRoot\Private\Resolve-And.ps1"
. "$PSScriptRoot\Private\Resolve-Block.ps1"
. "$PSScriptRoot\Private\Resolve-Command.ps1"
. "$PSScriptRoot\Private\Get-Node.ps1"
. "$PSScriptRoot\Private\Resolve-If.ps1"
. "$PSScriptRoot\Private\Resolve-Or.ps1"
. "$PSScriptRoot\Private\Resolve-WhileLoop.ps1"
. "$PSScriptRoot\Private\Resolve-Function.ps1"
. "$PSScriptRoot\Private\Resolve-Expansion.ps1"
. "$PSScriptRoot\Private\Resolve-RoundBrackets.ps1"
. "$PSScriptRoot\Private\Resolve-DoubleQuoteString.ps1"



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
        $CurrentToken = Get-NextNode -State $State

        $Node = Get-Node -State $State -ErrorHandler $ErrorHandler -Token $CurrentToken 

        if ($null -eq $Node)
        {
            continue
        }

        Add-Node -State $State -Object $Node
    }

    return $State.AST
}

function Get-NextNode
{
    param (
        [PSCustomObject]$State,
        [bool]$IncludeWhitespace = $false #typically don't care about whitespace
    )

    $OutputToken = $State.Tokens[($State.Index)]
    $State.Index += 1

    if (-not $IncludeWhitespace)
    {
        while ($OutputToken.Type -eq "Space")
        {
            $OutputToken = $State.Tokens[($State.Index)]
            $State.Index += 1
        }
    }

    return $OutputToken
}
function Get-PreviousNode
{
    param (
        [PSCustomObject]$State
    )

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
function Test-NextNode
{
    param (
        [PSCustomObject]$State,
        [TokenType]$Type
    )

    if ($State.Tokens[$State.Index].Type -eq $Type)
    {
        $State.Index += 1
        return $true
    }
    return $false
}