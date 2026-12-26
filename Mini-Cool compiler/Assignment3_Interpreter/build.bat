@echo off
set FLEX=flex
set BISON=bison
where flex >nul 2>nul || set FLEX=win_flex
where bison >nul 2>nul || set BISON=win_bison
%BISON% -d parser.y || exit /b 1
%FLEX% scanner.l || exit /b 1
gcc -std=gnu99 -o parser.exe parser.tab.c lex.yy.c ast.c interp.c -lm || exit /b 1
echo Built parser.exe
