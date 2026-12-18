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
        SingleQuoteString {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
        DoubleQuoteString {
            $Command = Resolve-Command -State $State -CommandToken $Token -ErrorHandler  $ErrorHandler
            return $Command
        }
        WhileLoop {
            $Loop = Resolve-WhileLoop -State $State -ErrorHandler $ErrorHandler
            return $Loop
        }
        BeginStmt {

            #needs to be followed by newlien or semicolon to be valid
            if (-not ((Test-NextNode -State $State -Type NewLine) -or 
                  (Test-NextNode -State $State -Type NewLine))
               )
            {
                $ErrorHandler.ReportError($State.Tokens[$State.Index], "Unexpected token `"$((Get-NextNode -State $State).Lexeme)`"")
                return $null
            }

            $Block = Resolve-Block -State $State -ErrorHandler $ErrorHandler

            return $Block
        }
        IfStmt {
            $IfBlock = Resolve-If -State $State -ErrorHandler $ErrorHandler
            return $IfBlock
        }
        Not {
            $CommandToken = Get-NextNode -State $State
            $Command = Resolve-Command -State $State -CommandToken $CommandToken -ErrorHandler  $ErrorHandler

            return [NotCommand]::new($Command)
        }
        Func {
            $Function = Resolve-Function -State $State -ErrorHandler $ErrorHandler
            return $Function
        }

        #The below types throw an error
        ElseStmt {
            $ErrorHandler.ReportError($State.Tokens[$State.Index], "Unexpected `"else`" outside if statment")
            return $null
        }
    }

    return $null
}  