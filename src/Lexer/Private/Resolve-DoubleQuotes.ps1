<#
.SYNOPSIS
    Function for lexing single double strings
#>

function Resolve-DoubleQuotes
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )
    $Output = [System.Collections.Generic.List[string]]::new()
    $String = [System.Text.StringBuilder]::new()
    
    while (($State.Index -le $File.Length) -and (-not (Test-NextToken -State $State -File $File -Char '"')))
    {
        $Char = Get-NextToken -State $State -File $File
        if ($Char -eq '\')
        {
            if (Test-NextToken -State $State -File $File -Char '"')
            {
                $null = $String.Append('"')
            }
            elseif (Test-NextToken -State $State -File $File -Char "\")
            {
                $null = $String.Append("\")
            }
            elseif (Test-NextToken -State $State -File $File -Char "$")
            {
                $null = $String.Append("$")
            }
            elseif (Test-NextToken -State $State -File $File -Char "`n")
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
            if (Test-NextToken -State $State -File $File -Char '(') #comamnd expansion
            {
                $String.Append('(')
                while (($State.Index -le $File.Length) -and (-not (Test-NextToken -State $State -File $File -Char ')'))) #TODO - handle end of string with error
                {
                    $Char = Get-NextToken -State $State -File $File
                    $String.Append($Char)
                }
                $String.Append(")") #attach closing bracket
            }
            else #variable expansion
            {
                while (($State.Index -le $File.Length) -and ((-not (Test-NextToken -State $State -File $File -Char ' ')) -or (-not (Test-NextToken -State $State -File $File -Char '"')))) #TODO - handle end of string with error
                {
                    $Char = Get-NextToken -State $State -File $File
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