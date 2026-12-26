@echo off
set FLEX=flex
where flex >nul 2>nul || set FLEX=win_flex
%FLEX% scanner.l || exit /b 1
gcc -std=gnu99 -o scanner.exe lex.yy.c main.c || exit /b 1
echo Built scanner.exe
