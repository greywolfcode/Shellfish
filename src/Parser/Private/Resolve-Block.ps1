<#
.SYNOPSIS
    Function for parsing block statments
#>

function Resolve-Block
{
    param (
        [PSCustomObject]$State,
        [ErrorHandler]$ErrorHandler,
        [bool]$AllowElse = $false
    )

    $Commands = [System.Collections.Generic.List[object]]::new()

    if ($State.Index -ge $State.Tokens.Count)
    {
         $ErrorHandler.ReportError($State.Tokens[-1], "Expected command or end, but found EOF")
         return $null
    }

    #The caller has already found the beginning of the block, so only need to check for the end
    while ((-not (Test-NextNode -State $State -Type EndStmt)) -and
           (-not ($AllowElse -and (Test-NextNode -State $State -Type ElseStmt))) #handle if statments ending a block with else
          )
    {
        if ($State.Index -ge $State.Tokens.Count)
        {
            $ErrorHandler.ReportError($State.Tokens[-1], "Expected end, but found EOF")
            return [Block]::new($Commands)
        }
        
        $CurrentToken = Get-NextNode -State $State
        $Node = Get-Node -State $State -Token $CurrentToken -ErrorHandler $ErrorHandler

        #handle non-error tokens that aren't nodes (i.e. extra newlines)
        if ($null -ne $Node)
        {
            $Commands.Add($Node)
        }

    }

    $Block = [Block]::new($Commands)

    return $Block
}