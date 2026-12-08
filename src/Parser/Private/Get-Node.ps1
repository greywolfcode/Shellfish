<#
.SYNOPSIS
    Function for getting node given a token
#>

function Get-Node
{
    param (
            [PSCustomObject]$State,
            [Token]$Token
        )

    switch ($Token.Type)
    {
        String {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
    }
}