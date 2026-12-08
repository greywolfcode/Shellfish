<#
.SYNOPSIS
    Function for lexing single quoted strings
#>

function Resolve-SingleQuotes
{
    param (
        [PSCustomObject]$State,
        [string]$File
    )

    $String = [System.Text.StringBuilder]::new()

    while (($State.Index -le $File.Length) -and (-not (Test-NextToken -State $State -File $File -Char "'")))
    {
        $Char = Get-NextToken -State $State -File $File

        if ($Char -eq '\')
        {
            if (Test-NextToken -State $State -File $File -Char "'")
            {
                $null = $String.Append("'")
            }
            elseif (Test-NextToken -State $State -File $File -Char "\") #needs to be seperate from else calsue so the index is incremented
            {
                $null = $String.Append("\")
            }
            else 
            {
                $null = $String.Append("\")
            }
        }
        else 
        {
            $null = $String.Append($Char)
        }
    }

    return $String.ToString()
}