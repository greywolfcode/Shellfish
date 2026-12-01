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
}