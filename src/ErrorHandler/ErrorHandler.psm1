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
        #flag to tell the shell not to do next stage
        $this.HadError = $true

        $Data = [ErrorHandler]::GetLineData($Token)

        Write-Error $Message
        if ($Token.File -ne "") #only print line information when script is run from a file
        {
            Write-Error "$($Token.Filename) (line $($Data.LineNum))"
        }
        Write-Error $Data.Line 
        Write-Error "$(' ' * $Data.Offset)^"

        return 
    }

    hidden static [PSCustomObject] GetLineData([Token]$Token) 
    {
        $Data = [PSCustomObject]@{
            LineNum = 0
            Offset = 0
            Line = ""
        }

        $NewLines = 0;
        $LineStart = 0;
        $LineEnd = $Token.Location;

        #find start of line
        for ($i = 0; $i -le $Token.Location; $i++)
        {
           if ($Token.File[$i] -eq '\n')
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
        for ($i = $Token.Location; $i -le $Token.File.Length; $i++)
        {
            LineEnd++;
            if ($Token.File[$i] -eq '\n')
            {
                break;
            }  
        }

        #input final data
        $Data.LineNum = $NewLines
        $Data.Offset = $Token.Location - $LineStart
        $Data.Line = $Token.File.Substring($LineStart, $LineEnd - $LineStart)

        return $Data
    }
}