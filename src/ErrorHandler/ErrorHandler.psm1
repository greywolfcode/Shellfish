<#
.SYNOPSIS
    Error handling types
#>

using module ..\DataStorage\DataStorage.psd1

class ErrorHandler 
{
    [bool]$HadError

     ErrorHandler() {
        $this.HadError = $false
    }

    [void] ReportError([Token]$Token, [string]$Message) 
    {
        $this.ReportError($Token.File, $Token.FileName, $Token.Location, $Message)

        return 
    }
    [void] ReportError([string]$File, [string]$FileName, [int]$Location, [string]$Message) 
    {
        #flag to tell the shell not to do next stage
        $this.HadError = $true

        $Data = [ErrorHandler]::GetLineData($File, $Location)

        [Console]::Error.WriteLine($Message)
        if ($File -ne "") #only print line information when script is run from a file
        {
            [Console]::Error.WriteLine("$($Filename) (line $($Data.LineNum))")
        }
        [Console]::Error.WriteLine($Data.Line )
        [Console]::Error.WriteLine("$(' ' * $Data.Offset)^")

        return 
    }

    hidden static [PSCustomObject] GetLineData([string]$File, [int]$Location) 
    {
        $Data = [PSCustomObject]@{
            LineNum = 0
            Offset = 0
            Line = ""
        }

        $NewLines = 0;
        $LineStart = 0;
        $LineEnd = $Location;

        #find start of line
        for ($i = 0; $i -le $Location; $i++)
        {
           if ($File[$i] -eq '\n')
           {
               $NewLines++;

                # Set start of line to one past index of \n
                # There should never be a case where this
                # could throw an out of bounds error because
                # the newline must always before the location
                LineStart = $i + 1;
           } 
        }

        #find end of line
        for (; $LineEnd -le $File.Length -1; $LineEnd++)
        {
            if ($File[$i] -eq '\n')
            {
                break;
            }  
        }

        #input final data
        $Data.LineNum = $NewLines
        $Data.Offset = $Location - $LineStart

        $Data.Line = $File.Substring($LineStart, ($LineEnd - $LineStart))

        return $Data
    }
}