<#
.SYNOPSIS
    Function for getting node given a token
#>

function Get-Node
{
    param (
            [PSCustomObject]$State,
            [ErrorHandler]$ErrorHandler,
            [Token]$Token
        )

    switch ($Token.Type)
    {
        String {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
        WhileLoop {
            $Loop = Resolve-WhileLoop -State $State -ErrorHandler $ErrorHandler
            return $Loop
        }
    }
}