<#
.SYNOPSIS
    Datatype storage for Shellfish lexer/parser

.DESCRIPTION
    A collection of datatypes for storing data from the apreser and lexer
#>

enum TokenType
{
    #commands
    Command
    Flag     # called switch in fish docs, but is "Switch" is keyword in PowerShell
    String

    SingleQuoteString
    DoubleQuoteString
    EscapeChar

    #read/write/append redirection
    Read
    ReadOrNull
    WriteStdOut
    WriteStdErr
    AppendStdOut
    AppendStdErr
    NoClobberWrite 
    Pipe

    #job control
    BackgroundJob

    #functions
    Func  #Fish uses "function", but so does PowerShell

    #conditons
    IfStmt
    ElseStmt
    And
    Or 
    Not 
    SwitchStmt
    CaseStmt

    #loops
    WhileLoop
    ForLoop
    InExpr
    BreakStmt
    ContinueStmt

    #blocks
    BeginStmt

    #blocks - fucntions, if, loops, etc.
    EndStmt #Fish uses "end", but so does PowerShell

    #variables
    Variable

    #operators
    LeftRoundBracket
    RightRoundBracket
    LeftSquareBracket
    RightSquareBracket
    LeftCurlyBracket
    RightCurlyBracket
    DollarSign
    Comma
    SemiColon
    Asterisk
    DoubleAsterisk
    Slash
    Ampersand
    Tilde

    #spacing
    Newline
    Space
}

class Token 
{
    $Lexeme
    [string]$FileName
    [string]$File
    [int]$Location
    [TokenType]$Type

     Token($Lexeme, [string]$FileName, [string]$File, [int]$Location, [TokenType]$Type) {
        $this.Lexeme = $Lexeme
        $this.FileName = $FileName
        $this.File = $File
        $this.Location = $Location
        $this.Type = $Type
    }
}

class Command
{
    [Token]$Token
    [string]$Command 
    [string[]]$Flags

    Command([Token]$Token, [string]$Command, [string[]]$Flags) {
        $this.Token = $Token
        $this.Command = $Command
        $this.Flags = $Flags
    }
}

class AndCommand
{
    [object]$CommandOne #object so it can contain other and/or
    [object]$CommandTwo

    AndCommand([object]$CommandOne, [object]$CommandTwo) {
        $this.CommandOne = $CommandOne
        $this.CommandTwo = $CommandTwo
    }
}

class OrCommand
{
    [object]$CommandOne #object so it can contain other and/or
    [object]$CommandTwo

    OrCommand([object]$CommandOne, [object]$CommandTwo) {
        $this.CommandOne = $CommandOne
        $this.CommandTwo = $CommandTwo
    }
}

class NotCommand
{
    [object]$Command

    NotCommand([object]$Command) {
        $this.Command = $Command
    }
}

class Block 
{
    [System.Collections.Generic.List[object]]$Commands

    Block([System.Collections.Generic.List[object]]$Commands) {
        $this.Commands = $Commands
    }
}

class WhileLoop
{
    [object]$Condition
    [Block]$Commands

    WhileLoop([object]$Condition, [Block]$Commands) {
        $this.Condition = $Condition
        $this.Commands = $Commands
    }
}

class IfStatment 
{
    [object]$Condition
    [Block]$TrueCommands
    [Block]$FalseCommands # "else if" is syntactic sugar for making a nested if inside the else block

    IfStatment([object]$Condition, [Block]$TrueCommands, [Block]$FalseCommands) {
        $this.Condition = $Condition
        $this.TrueCommands = $TrueCommands
        $this.FalseCommands = $FalseCommands
    }
}

class FunctionDclr 
{
    [string]$Name
    [Block]$Commands

    FunctionDclr([string]$Name, [Block]$Commands) {
        $this.Name = $Name
        $this.Commands = $Commands
    }
}

class VariableExpansion
{
    [string]$Name

    VariableExpansion([string]$Name) {
        $this.Name = $Name
    }
}

class CommandExpansion
{
    [System.Collections.Generic.List[object]]$Commands

    CommandExpansion([System.Collections.Generic.List[object]]$Commands) {
        $this.Commands = $Commands
    }
}

class DereferenceOperator
{
    [string]$Name

    DereferenceOperator([string]$Name) {
        $this.Name = $Name
    }
}

class DoubleQuoteString
{
    [System.Collections.Generic.List[object]]$Parts #needs to store expansion objects and normal strings

    DoubleQuoteString([System.Collections.Generic.List[object]]$Parts) {
        $this.Parts = $Parts
    }
}