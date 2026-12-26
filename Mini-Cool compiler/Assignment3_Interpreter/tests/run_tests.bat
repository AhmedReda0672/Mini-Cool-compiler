@echo off
rem Run from the Assignment3_Interpreter folder, after build.bat
for %%f in (tests\*.cl) do (
    parser.exe < %%f > out.txt
    fc out.txt tests\%%~nf.expected >nul && echo PASS %%f || echo FAIL %%f
)
del out.txt
