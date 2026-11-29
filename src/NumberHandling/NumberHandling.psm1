<#
.SYNOPSIS
    Collection of functions for handling numbers
#>

function Test-Hex
{
    param (
        [string]$String
    )

    return $String -match '^[0-9a-fA-F]+$'
}

function Test-Octal
{
    param (
        [string]$String
    )

    return $String -match '^[0-7]+$'
}