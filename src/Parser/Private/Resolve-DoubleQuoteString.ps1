<#
.SYNOPSIS
    Function for parsing commands
#>

function Resolve-DoubleQuoteString
{
    param (
        [PSCustomObject]$State,
        [Token]$Token,
        [ErrorHandler]$ErrorHandler 
    )

    $Parts = [System.Collections.Generic.List[object]]::new()

    foreach ($String in $Token.Lexeme )
    {
        if ($String[0] -eq '$')
        {
            if ($String[1] -eq '(')
            {
                #get tokens, the Lexer has placed Tokens into the List
                $Tokens = [System.Collections.Generic.List[Token]]::new()

                foreach ($Part in $String)
                {
                    if (($null -ne $Part) -and ($Part -is [Token]))
                    {
                        $Tokens.Add([Token]$Part)
                    }
                }
                #use Parser's functions to handle command expansion, as Lexer already processed the Tokens (ResolveDoubleQuotes.ps1, line 68)
                $Expansion = Get-AST -Tokens $Tokens -FileName $ErrorToken.FileName -ErrorHandler $ErrorHandler
            }
            else 
            {
                $Expansion = $String[1, ($String.Count - 1)]
            }

            $Parts.Add($Expansion)
        }
        else 
        {
            $Parts.Add($String)
        }
    }

    return [DoubleQuoteString]::new($Parts)
}