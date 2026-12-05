<#
.SYNOPSIS
    Function for parsing and commands
#>

function Resolve-And
{
    param (
        [PSCustomObject]$State,
        [Command]$CommandOne
    )

    if ($State.Index -ge $State.Tokens.Count)
    {
        #TODO throw error - no new command
        return
    }

    $CurrentToken = Get-Next -State $State
    switch ($CurrentToken.Type)
    {
        String {
            $CommandTwo = Resolve-Command -State $State -CommandToken $CurrentToken
        }
        default {
            #TODO throw error - invalid command
        }
    }

    $Command = [AndCommand]::new($CommandOne, $CommandTwo)
    return $Command
}