# Mini-Cool Compiler

A scanner, a parser and a tree-walking interpreter for **Mini-Cool**, a small untyped language based on Cool. Written in C with Flex and Bison as compiler course assignments.

```
source file  ->  Scanner (Flex)  ->  Parser (Bison)  ->  Syntax tree  ->  Interpreter
```

## Project structure

| Folder | What it does |
|---|---|
| [`Assignment1_Scanner`](Assignment1_Scanner) | Splits the source into tokens and reports lexical errors |
| [`Assignment2_Parser`](Assignment2_Parser) | Checks the grammar and recovers from syntax errors |
| [`Assignment3_Interpreter`](Assignment3_Interpreter) | Builds a syntax tree, prints it and runs the program |

Each folder is self-contained and builds on its own.

## The language

```
var total = 0;
var i;
for i = 1; i <= 3; i = i + 1 loop
  total = total + i;
pool
if total > 5 then
  print("big");
else
  print(-total);
fi
```

- Untyped variables declared with `var`; values are numbers or strings
- `print`, `if / then / else / fi`, `for ... loop ... pool`, and `{ }` blocks
- Arithmetic, comparison and unary minus operators
- Case-insensitive keywords (`true` and `false` must start with a lowercase letter)
- Line comments `//` and nested block comments `/* */`

The `for` loop and unary minus are added in Assignment 3.

## Build and run

**Requirements:** GCC, Flex and Bison 3.x (on Windows, [WinFlexBison](https://github.com/lexxmark/winflexbison) works).

### Windows (Command Prompt)

```bat
cd Assignment3_Interpreter
build.bat
parser.exe < tests\good.cl
tests\run_tests.bat
```

In PowerShell, run the commands through `cmd`, because `<` redirection is not supported there.

### Linux

```sh
cd Assignment3_Interpreter
make
./parser < tests/good.cl
make test
```

The first assignment builds `scanner` instead of `parser`, and its main test file is `tests/test.cl`.

## Example

Input:

```
var x = 5;
print(x * 2);
```

Output (syntax tree, then the program's output):

```
VAR x
  NUM 5
PRINT
  OP *
    ID x
    NUM 2
---
10
```

## Tests

Every `tests/*.cl` file has a matching `.expected` file with its expected output. All of them pass on Linux and Windows.

The scanner keeps the two end-of-file errors in separate files (`eof_string.cl`, `eof_comment.cl`), since each one must be at the very end of its input.

## Design notes

- **Scanner:** start conditions handle strings and nested comments; only the first error of a string is reported.
- **Parser:** operator precedence is declared with `%left` and `%nonassoc`, with no Bison conflicts. It recovers at the next `;` using `error ';'`.
- **Interpreter:** `ast.c` builds and prints the tree, `interp.c` runs it with a single global symbol table.
- **Limits:** programs nested more than 3000 levels deep are rejected instead of crashing.

Choices made where the assignment text leaves room:

- Two-character operators are printed as `'=='`, `'!='`, `'<='`, `'>='`, and boolean keywords as `TRUE` / `FALSE`.
- A float needs digits on both sides of the point (`3.5`).
- Special characters in strings are shown escaped in the token list and syntax tree.
- A "condition is not a number" error reports the line of the `if` / `for` node.
