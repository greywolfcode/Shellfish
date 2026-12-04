<#
.SYNOPSIS
    Function for parsing commands
#>

function Resolve-Command
{
    param (
        [PSCustomObject]$State,
        [Token]$CommandToken #the main parser loop has already gotten the command's token
    )

    $Flags = [System.Collections.Generic.List[string]]::new()
    $FoundSemicolon = $false #and/or on commands comes after semicolon, this flag tells parser to check for those

    while ($State.Index -lt $State.Tokens.Count)
    {
        $CurrentToken = Get-Next -State $State
        if (($CurrentToken.Type -eq [TokenType]::SemiColon))
        {
            $FoundSemicolon = $true
            break
        }
        elseif (($CurrentToken.Type -eq [TokenType]::NewLine))
        {
            break
        }
        
        switch ($CurrentToken.Type)
        {
            String {
                $Flags.Add($CurrentToken.Lexeme)
            }
        }
    }

    $Command = [Command]::new($CommandToken, $CommandToken.Lexeme, $Flags.ToArray())

    Add-Node -State $State -Object $Command
}