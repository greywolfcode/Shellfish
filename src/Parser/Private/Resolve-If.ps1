<#
.SYNOPSIS
    Function for parsing if/else if/else statements
#>

function Resolve-If
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler 
    )

    if ($State.Index -ge $State.Tokens.Count)
    {
         $ErrorHandler.ReportError($State.Tokens[-1], "Expected command, but found EOF")
         return $null
    }

    $CurrentToken = Get-NextNode -State $State

    if (($CurrentToken.Type -eq "String") -or ($CurrentToken.Type -eq "SingleQuoteString") -or ($CurrentToken.Type -eq "DoubleQuoteString"))
    {
        #condition is just a normal command in fish
        $Condition = Resolve-Command -State $State -CommandToken $CurrentToken -ErrorHandler  $ErrorHandler
    }
    elseif ($CurrentToken.Type -eq "Not")
    {
        $CommandToken = Get-NextNode -State $State
        $Command = Resolve-Command -State $State -CommandToken $CommandToken -ErrorHandler  $ErrorHandler

        $Condition = [NotCommand]::new($Command)
    }
    else 
    {
        $ErrorHandler.ReportError($CurrentToken, "Expected command, but found `"$($CurrentToken.Type)`"")
        return $null
    }

    $TrueCommands = Resolve-Block -State $State -ErrorHandler $ErrorHandler -AllowElse $true

    $BlockEnd = Get-PreviousNode -State $State

    if ($BlockEnd.Type  -eq "ElseStmt") #this will capture any "else if"s there are
    {
        if (Test-NextNode -State $State -Type IfStmt)
        {
            $FalseCommands = [Block]::new((Resolve-If -State $State -ErrorHandler $ErrorHandler))
        }
        else
        {
            $FalseCommands = Resolve-Block -State $State -ErrorHandler $ErrorHandler
        }
    }
    else 
    {
        $CommandList = [System.Collections.Generic.List[object]]::new()
        $FalseCommands = [Block]::new($CommandList)
    }

    return [IfStatment]::new($Condition, $TrueCommands, $FalseCommands)
}