# Journal

### Total Time: 20hr 33min

---

## Journal #1 - Setup

### Time: 49 minutes

In this session, I setup the main base for the project- namely the main file, and all the basic input parameters. 

These are:

- Help
- License
- InputFile

This is my first time using PowerShell, so I referenced the [Microsoft PowerShell docs](https://learn.microsoft.com/en-us/powershell/scripting/developer/help/examples-of-comment-based-help?view=powershell-7.6) when designing the help message. I thought it would be interesting to try to jump right into the project (based on the maybe faulty rational that PowerShell can't be all that different from other language, right?), and so this session ahs taken me a bit longer than setup normally would. There were two main areas of syntax that I was surprised about. Firstly, using "-ne" for not equals. I tried a few not equals combinations before looking it up. The other was "elseif", I at first tried "else if" and "elif". I think I might have to be a bit faster on looking up basic syntax in future.


After getting over the syntax confusion, I implemented handling for Help and License parameters. I did switch from MIT to GPL 2.0 partway through, and had to replace my License printout, but I think this is for the best so I have the same license as the actual Fish shell.


Help output : 
![Help Output](./journal_one_help_output.png)


## Journal 2 - Data Storage

### Time: 58 Minutes

In this session, I set up a module for holding data storage components. As PowerShell has the option to be object oriented, I decided to use a class for Token storage, and I decided to use an Enum for storing the possible token types. To figure out which token types I needed, I read through the [fish documentation](https://fishshell.com/docs/current/language.html#combining-different-expansions), a slightly tedious task, but at least it got me more familiar with the fish language. For token types that conflicted with PowerShell keywords, I tried a bunch of different options form a shortened form to appending "Block", but ended up with appending "Stmt" or "Expr" to the end of the type to differentiate it.


All of this is organized into a PowerShell module, so it hopefully will be useable in each system of the interpreter. For my modules, I'm basing the file organization on [this article](https://dev.to/playfulprogramming/how-to-write-better-powershell-scripts-architecture-and-best-practices-emh).


## Journal 3 - First Lexer Output

### Time: 1hr 51min

The Lexer is finally up and able to produce output. Currently all it can parse is single and double ampersands ("&" & "&&"), but it should be much faster add parsing for other tokens now that the infrastructure is setup.


The first step was setting up the Lexer module itself. After having setup the DataStorage module, this went fairly smoothly. The only major problems I had were with importing the DataStorage module. Firstly, I found that importing DataStorage by placing it into NestedModules in the manifest worked better than an import at the top of the file. The other problem once I had that figured out was that I forget to point the DataStorage module manifest to the actual DataStorage code (oops). 


Once that worked, I setup the main Lexer function, Get-Tokens. This function was originally Tokanize-String, but this required a verbose flag on import, as "Tokanize" is not part of the PowerShell approved verbs list, so I swapped it to an approved verb. This main function has a few steps. First, it splits the inputted code string into lines, and loops through them. Then, it loops until the State index reaches the end of the line. I'm not using a for loop for this so other functions that do parts of parsing can increment this index. For example, the function Test-Next tests if the next character matches the inputted one. If it does, the index is incremented and true is returned, otherwise false is returned. After parsing all the lines, the Lexer returns a List of Tokens which will eventually be passed into the Lexer. For now, the outputs are just being displayed to the screen.


One final note is that I'm using System.Collections.Generic.List to store tokens, not the default PowerShell array. PowerShell arrays have a fixed size upon creation, and I don't know how many tokens I will have, so I'm using the collection recommended by the [docs](https://learn.microsoft.com/en-us/powershell/scripting/learn/deep-dives/everything-about-arrays?view=powershell-7.6#generic-list).


![Lexer Output](./journal_two_lexer_output.png)


## Journal 4 - More tokens

### Time: 2hr 38min

The Lexer now has support for all the basic operators, as well as double and single quoted strings. Adding the operators was a fairly simple matter after having one operator was done. I could mostly copy and paste other lines, and just change what token it is handling. 


Strings were a little bit harder. Due to escape codes being more complicated, I gave string handling their own files and functions. Single quoted strings were the simplest, as they only have to handle escaping the single quote and backslash. Double quotes, however, have to handle variable and command expansions. To allow this, I had to change the Token class so it stores the Lexeme using a generic type, not a string, allowing double quoted strings to use a List to store each part of the string. 


At this point, everything was going fairly well. I had operators, single quoted string, and expansion free double quoted strings. However, while implementing the list-based expansion handling, I ran into a problem that took me quite a while to debug. When the tokens were being printed, double quoted string that had expansions had eight extra spaces tacked onto the beginning of the lexeme. I started by reading and testing the Lexer code, but couldn't see anywhere eight spaces could be added. During this debugging process, I also learned a little bit more about the quirks in PowerShell. Based on how PowerShell was acting, I suspect that for each session it caches all modules that are not the main file, as I would regularly have to kill the terminal to see the affect of my changes on the Lexer. Killing the terminal has started to become a habitually first debugging step, but when I was first realising this, I would often try a bunch of changes to figure out why the result I wanted wasn't working, before realising that my code was right, it just wasn't being run. After a while, I decided to move on from the looking at the processing code, and started analysing the actual Token output. From this I realised that the lexeme was a string not a list... As it turns out, when I made the lexeme variable generic in the Token class, I forgot to change the Add-Token function, causing PowerShell to cast my List to a string, which appears to have added the extra spaces. With that out of the way, double quoted string can be processed, finishing up special character handling.


This session took a while, but a large chunk of the Lexer is implemented, with commands being next on the list.


![Lexer Output](./journal_four_lexer_output.png)


## Journal 5 - Escape Codes

### 2hr 49min

I didn't originally intend to have a separate session for escape codes, but they took far longer than I had originally anticipated. There are a lot of escape codes, so I separated the Resolve-Escape function into its own file for better organisation. Although the entire function is made of a large if-elseif-else block, I have divided it into some main sections of similar types of codes.


This first section handles the newline based escapes. In fish, a backslash and then a newline just removes the newline entirely. There are a couple occasions where I want no token to be added, so I made the function return null, and placed a null check in the Lexer before creating a new Token. This section is very simple, just checking for a newline and returning null, but there is an interesting compatibility note here. As fish is meant for Unix based systems, it only escapes on a linefeed. As part of the purpose of this project is to make a fish shell that works well on Windows, I had to decide if I should remove CRLF or jut LF. (fish does have a section for installing on Windows on its website, but all of its options are ways of running Linux/Unix apps on Windows, not a Windows native app.) I ultimately decided that I should remove the newline on CRLF and LF to make the shell more Windows compatible. This does mean that it will remove an escaped carriage return, but there isn't an easy way to type carriage returns anyway, so I doubt it will cause an issue for other scripts.


The second section are escape coeds that escape special characters, such as \', \;, and \$. This was actually the first section that I made, but the last one to be functional. I originally used a switch statement for escape codes, but I wasn't getting output, so I switched to a large if statement instead. This still didn't work, so I eventually just moved on. As it turns out, the problem was how the Test-next and Get-Current functions were altering the state. Test-Next was originally made for lexing tokens such as "&" and "&&", and in that job I needed it to increment the index if it found the right token. However, in this situation, I actually wanted to return the character that it was finding. To fix this, I created a Get-Previous function, which solved the problem completely.


The third section is the more "typical" escape characters, such as \n and \t. PowerShell uses the backtick (`) for escape codes, but other than that it was a simple one to one translation. This was the simplest section by far.


The final section are the Unicode escape codes, which take in numbers and return the specified Unicode character. This section took a while, mostly because I wanted this to work smoothly. I have actually written an escape code parser before, but it was a hacked together parser. For this one, I wanted it to be easier to read, and be more solid. One of the ways i tried to do this was by how I collected the values specifying the Unicode character. In my other escape parser, I used a bunch of stacked if statements and separate variables to get each character. I originally did that for this project, but switched it to using a for loop (for specific number of characters) and an array, as it meant less copy and pasted code, so hopefully less bugs. This section was also the fist time I used the debugger. As it happened I had placed these sections is the wrong lock so they never got run, which I only realised once I started stepping through the code.


With this session, escape codes are functional and hopefully the lexer will be finished soon.


![Lexer Output](./journal_five_escape_codes.png)


## Journal 6 - Strings and Errors

### Time: 2hr 44min


This was (hopefully) the final session on the Lexer. With both error handling and string handling complete, everything is prepared to start the Parser next session.


The first part of the session was string handling. The fish shell treats all non control tokens as strings, so now that all the other tokens are done, every other symbol needs to be made into string tokens. The only exception to this are the keywords, such as if, function, while, etc. To do this, I made two hash tables, one to store tokens that stop string, such as "&", ";", and "*", and another to store keywords. I did have one problem with the keywords table, that I couldn't put the enum values into the hash table. However, PowerShell will automatically convert strings, so the hash table contains strings instead.


I had a few more bugs to debug with the string handling was that the output was ending up vary strange. 



```
Capacity MaxCapacity Length 
-------- ----------- ------ 
16       2147483647  0 
                     1 
                     1
```


The reason was actually very simple. I had forgotten that when using the StringBuilder (a .Net class), that I have to set the output to null. I copied the Stringbuilder consturctor from the single/double quoted strings handling, but didn't copy any of the Append calls. As it turns out, when I lloked up how to fix it, I solved it in a differnt way than in the string handling functions. There, I assigned the output to `$null`, but here I cast them to `[void]`.

The final bug to fix was the first characchter being removed. I needed to include the charachter used for checking in the switch statement, so i added a check above the charachter colelcting loop.


I also added error handling to the Lexer in this session. This error handling is based off [another error handler I wrote](https://github.com/greywolfcode/Espresso/tree/main/src/main/java/io/github/greywolfcode/espresso/errorreporting). This one is mostly a translation of from java to PowerShell. Fortunately, PowerShell allwos method overlaoding in classes just like Java does.


There was one main problem when I was adding error handling: module importing. I had placed the moduels I wanted to import into the "NestedModules" section of the manifest, but didn't realise I still needed a "using module" statement in the file itself. Another interstign ntoe is that I ended up using the .Net function for writing to standard error, as PowerShell's own Write-error function prints "Write-Error" before the message.


With the string handlign and error handling done, the Lexer is finished, and it is time for the parser.


![Lexer Output](./journal_six_error.png)


## Journal 7 - Parsing Commands

### Time: 2hr 54min


In this session, I started the Parser. Currently, commands, including "and" and "or" are handled. 


The Parser has a similar layout to the Lexer: it has a main state held in a PSCustomObject, and a main loop looping through the list of Tokens. Beyond this, there were a number of design questions remaining. Firstly, how to store each node? I could do it like Tokens, which have a single class, and a type parameter. However, I opted to give each node its own class, as different nodes will have different parameters. For example, the And/Or nodes each store two commands, whereas the Command node stores the command token and a list of flags. With that decided, the final decision was how to store the nodes. I decided to use "System.Collections.Generic.List[object]", as a simple way to make a dynamically sized list of different node classes.


Another important design decision was how to set up the Parser's main loop. When I made the basic Parser for basic commands, I made the Resolve-Command function add the node itself after it was created. This made sense for the simple parsing function, as it was the simpler option. However, after finishing the basic command parsing, and starting the and/or parsing, I realised that this wouldn't work. Because the and/or token comes between the two commands, not at the start, my plan for this was to detect the and/or, and call it from the command parsing by passing the command to the and/or parser. I wanted a consistent system across functions to handle adding nodes, instead of having it spread across many functions, and having to handle passing the object around and adding it was getting more complicated. For this reason, I am having the parsing helper functions return the node to add, and adding them in the Parser's main loop.


The main issues in this session were all design ones, trying different methods for making the Parser and seeing what worked. Beyond that, there were some small errors that took some debugging, such as forgetting the dollar sign on variables or flipping a "greater than or equal" into a "less than". There was one interesting error, thought, that really made clear the benefits of DRY code. The way the Lexer and Parser are setup, is to have a series of helper functions, for getting the next token/node, checking if the next token/node is the one passed to the function. When I was copying the functions I needed from the Lexer so I could use them for the Parser, I accidently added a plus 1 to the Test-Next function, so it was testing the token two past, not the next one. Because I wasn't repeating the checks, I only had to make one change once I realised what the problem was.


With that done, the Parser can now handle basic commands, and is one step closer to being a functioning shell.


![Parser Output](./journal_seven_commands.png)


## Journal 8 - Blocks

### Time: 2hr 01 min


Two more nodes were added to the Parser in this session: while loops and basic blocks, and a bunch of smaller changes were made to support those.


The first smaller change was getting out of the REPL and adding file support. With basic Lexing, there wasn't really a reason to do this, as I wasn't using many multiline commands. (As it turns out, I forgot to add the `begin` as a keyword because of this. Oops.). However, blocks and loops are easier to type out and test by running them from files. Files can now be running by passing a -F flag to the file when it is run. In order to do this, I moved the interpreter running into a separate function so it can be reused. An interesting fact about PowerShell is that in script files, functions have to be declared before they're used, so I had to place this new function at the top of the file. In the modules that make up the Lexer and parser, this is not the case, and all the helper functions are at the bottom.


A small note with file handling is that I have .gitignored any .fish scripts in the src folder. This is because those files are not actual code in the project, and instead are random scripts used to make sure the code is working. As they are also not full standardised tests, I have opted to leave them out. 


Another small change I made was to rename the Parser and Lexer helper functions. I was originally using "Get-Next", "Test-Next", etc. for both, but this confused VS Code with which function was which. Now the functions are annotated with "Token" or "Node" respectively to differentiate them.


Onto the major changes, the first one was to add while loops. The fish shell doesn't use Booleans like most other languages do, which actually makes parsing them much easier. In fact, ["true"](https://fishshell.com/docs/current/cmds/true.html) and ["false"](https://fishshell.com/docs/current/cmds/false.html) are in the [list of commands fish ships with](https://fishshell.com/docs/current/commands.html), and just set the error status of the last command. This means I can just reuse the command parser for getting the loop condition. This is also the first time I implemented block parsing, which just loops until it finds an "end" block.


The second node added was the begin...end blocks. For these I moved the block parsing from the while loop parsing into a separate file. It does essentially the same thing as it did before, but now return a block. It was while working on this section that I had one of the simplest but longest bugs during the project. I was testing a block, and the print out printing two commands. I spent a long time digging through the code trying to figure out where they were coming from. I had two commands inside my block, and so assumed that the block parsing was now broken, and it wasn't paring everything between the begin and end tokens. After tracing through the code and reviewing the block parsing code, I could find no error. Eventually I realised that as the block parsing had originally been part of the while loop parsing, and so was returning a list of commands not a Block object. Once I realised this, it was a simple fix. I made while loops also store a block object, not a List of Commands, both so the block parser could return a Block object, and I'm hoping it will mean I only have to have one function for interpreting blocks in the Interpreter. 


![Parser Output](./journal_eight_blocks.png)


## Journal 9 - If Statements

### Time: 1hr 19min


This is a slightly shorter session, but if statement parsing is now complete.


This session was mainly filled with small uninteresting bugs. However, there was one that pointed out a flaw in making a recursive decent parser. The way the parser handles "else if" statements is to place the next if statement into the else block. It is essentially the same thing, just with more nesting. Doing it this way simplifies the design, as the class for storing if statements only has to have a field for the if block and else block, not a variable number of "else if"s. However, as I was testing the if else if parsing, I was getting strange end of file errors. As it turns out, my mental model of the recursion has missed a step. How the original program worked was that if an else block was detected, Resolve-Block would be called. I thought that this would find the next IfStmt token, creating the else if. This worked, but I had neglected to think about the fact that calling Resolve-Block would cause it to look for a block, and it calling Resolve-If would cause it to look for another block. TO fix this, I had to check if there was an IfStmt token, and directly call Resolve-If


The moral of the story is that recursive decent parsing is a nice method, but you need to keep track of what functions are being called and when.


![Parser Output](./journal_nine_if.png)


## Journal 10 - Many Nodes

### Time: 2hr 40min


Basic nodes are starting to go faster. In this session I implemented seven nodes - not commands, function declarations, variable expansion, command expansion, the dereference operator, single quoted strings, and double quoted strings.


The majority of these were (mostly) simple to implement. Not commands are just followed with command detection. Function declarations are just blocks that have a name attached. Variable expansion, command expansion, and the dereference operator all use the dollar sign as the identifying token, but are mostly made up of identifying the next token for name or parsing the inside commands normally. Even single quoted strings are fairly simple, as the Lexer already parses the escape codes. However, adding the double quoted strings had some interesting complications.


Double quoted strings can contain both variable expansions and command expansions. The was the Lexer was handling those was to split the string into pieces, separating when it identified the dollar sign signaling an expansion. This posed a problem for command expansion, as the commands inside would need to be lexed and parsed , but the Lexer was just sending them back as a string. My first thought to solve this problem was to call the Lexer from the Parser, where I could lex and parse the commands in one step. However, this option had a major downside of requiring importing the Lexer into the Parser. I would prefer to limit imports to keep the program simpler, so I looked for another solution.


Eventually, I decided to still lex and parse the command tokens, but to split it between the Lexer and Parser. In the current implementation, the Lexer lexes the commands and returns a list of Tokens. The Parser can then parse those tokens with no import required. There is one major downside to this implementation, which is that the error handling will mess up the line numbers if the commands contain any errors. As I suspect that having large, complicated commands expanded in strings is not common practice, I felt this was a reasonable trade off for the simplicity of the final implementation.


![Parser Output](./journal_ten_lots.png)