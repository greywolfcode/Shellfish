<#
.SYNOPSIS
    Function for lexing single double strings
#>

function Resolve-DoubleQuotes
{
    param (
        [PSCustomObject]$State,
        [string]$Line
    )
    $Output = [System.Collections.Generic.List[string]]::new()
    $String = [System.Text.StringBuilder]::new()
    
    while (($State.Index -le $Line.Length) -and (-not (Test-Next -State $State -Line $Line -Char '"')))
    {
        $Char = Get-Next -State $State -Line $Line
        if ($Char -eq '\')
        {
            if (Test-Next -State $State -Line $Line -Char '"')
            {
                $null = $String.Append('"')
            }
            elseif (Test-Next -State $State -Line $Line -Char "\")
            {
                $null = $String.Append("\")
            }
            elseif (Test-Next -State $State -Line $Line -Char "$")
            {
                $null = $String.Append("$")
            }
            elseif (Test-Next -State $State -Line $Line -Char "`n")
            {
                $null = $String.Append("$")
            }
            else 
            {
                $null = $String.Append("\")
            }
        }
        elseif ($Char -eq '$')
        {
            #end current part of the line and start command/variable expansion
            if ($String.Length -gt 0)
            {
                $Output.Add($String.ToString())
            }
            $String.Clear()

            #start new expansion
            $String.Append($Char)
            if (Test-Next -State $State -Line $Line -Char '(') #comamnd expansion
            {
                $String.Append('(')
                while (($State.Index -le $Line.Length) -and (-not (Test-Next -State $State -Line $Line -Char ')'))) #TODO - handle end of string with error
                {
                    $Char = Get-Next -State $State -Line $Line
                    $String.Append($Char)
                }
                $String.Append(")") #attach closing bracket
            }
            else #variable expansion
            {
                while (($State.Index -le $Line.Length) -and ((-not (Test-Next -State $State -Line $Line -Char ' ')) -or (-not (Test-Next -State $State -Line $Line -Char '"')))) #TODO - handle end of string with error
                {
                    $Char = Get-Next -State $State -Line $Line
                    $String.Append($Char)
                }
            }
            #end expansion and start next part of line
            $Output.Add($String.ToString())
            $String.Clear()
        }
        else 
        {
            $null = $String.Append($Char)
        }
    }

    if ($String.Length -gt 0)
    {
        $Output.Add($String.ToString())
    }

    return $Output
}