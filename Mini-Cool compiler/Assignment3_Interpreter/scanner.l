/*
 * Mini-Cool scanner (Assignment 3)
 *
 * yylex() returns one token at a time and never prints anything.
 * The text of IDENT, INT, FLOAT, STRING and ERROR tokens is returned in
 * yylval.text (heap allocated; the caller owns it).
 */
%{
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

#define MAX_STRING 1024

int curr_lineno = 1;

static int  comment_depth = 0;
static char str_buf[MAX_STRING + 1];
static int  str_len = 0;
static const char *str_error = NULL;   /* first error of the current string */
static int  newline_pending = 0;

static int text_token(int token, const char *s)
{
    char *copy = malloc(strlen(s) + 1);
    if (copy == NULL)
        exit(EXIT_FAILURE);
    strcpy(copy, s);
    yylval.text = copy;
    return token;
}

static void str_add(char c)
{
    if (str_error != NULL)
        return;                        /* only the first error is kept */
    if (c == '\0')
        str_error = "String contains null character";
    else if (str_len >= MAX_STRING)
        str_error = "String constant too long";
    else
        str_buf[str_len++] = c;
}
%}

%option noyywrap nounput noinput
%option never-interactive nounistd

%x COMMENT STR

DIGIT   [0-9]
ID      [A-Za-z_][A-Za-z0-9_]*

%%

%{
    /* runs at the start of every call to yylex() */
    if (newline_pending) {
        curr_lineno++;
        newline_pending = 0;
    }
%}

 /* ---------- whitespace and comments ---------- */
\n                      { curr_lineno++; }
[ \t\r\f\v]+            { }
"//"[^\n]*              { }

"/*"                    { comment_depth = 1; BEGIN(COMMENT); }
"*/"                    { return text_token(ERROR, "Unmatched */"); }

<COMMENT>"/*"           { comment_depth++; }
<COMMENT>"*/"           { if (--comment_depth == 0) BEGIN(INITIAL); }
<COMMENT>\n             { curr_lineno++; }
<COMMENT>[^*/\n]+       { }
<COMMENT>[*/]           { }
<COMMENT><<EOF>>        {
                            BEGIN(INITIAL);
                            return text_token(ERROR, "EOF in comment");
                        }

 /* ---------- keywords (before the identifier rule) ---------- */
(?i:var)                { return VAR; }
(?i:def)                { return DEF; }
(?i:return)             { return RETURN; }
(?i:if)                 { return IF; }
(?i:then)               { return THEN; }
(?i:else)               { return ELSE; }
(?i:fi)                 { return FI; }
(?i:while)              { return WHILE; }
(?i:loop)               { return LOOP; }
(?i:pool)               { return POOL; }
(?i:for)                { return FOR; }
(?i:print)              { return PRINT; }
(?i:not)                { return NOT; }
t(?i:rue)               { return TRUE; }
f(?i:alse)              { return FALSE; }

 /* ---------- identifiers and numbers ---------- */
{ID}                    { return text_token(IDENT, yytext); }
{DIGIT}+"."{DIGIT}+     { return text_token(FLOAT, yytext); }
{DIGIT}+                { return text_token(INT, yytext); }

 /* ---------- operators and punctuation ---------- */
"=="                    { return EQ; }
"!="                    { return NE; }
"<="                    { return LE; }
">="                    { return GE; }
[-+*/%=<>(){},;]        { return yytext[0]; }

 /* ---------- strings ---------- */
\"                      { str_len = 0; str_error = NULL; BEGIN(STR); }

<STR>\"                 {
                            BEGIN(INITIAL);
                            if (str_error != NULL)
                                return text_token(ERROR, str_error);
                            str_buf[str_len] = '\0';
                            return text_token(STRING, str_buf);
                        }
<STR>\r?\n              {
                            /* the token ends on this line, so count the
                               newline only when scanning resumes */
                            BEGIN(INITIAL);
                            newline_pending = 1;
                            return text_token(ERROR, str_error != NULL ? str_error
                                              : "Unterminated string constant");
                        }
<STR>\\n                { str_add('\n'); }
<STR>\\t                { str_add('\t'); }
<STR>\\\r?\n            { curr_lineno++; str_add('\n'); }
<STR>\\(.|\n)           { str_add(yytext[1]); }
<STR>\\                 { /* lone backslash just before end of file */ }
<STR>[^\\\"\n\r]+       {
                            int i;
                            for (i = 0; i < (int)yyleng; i++)
                                str_add(yytext[i]);
                        }
<STR>\r                 { str_add('\r'); }
<STR><<EOF>>            {
                            BEGIN(INITIAL);
                            return text_token(ERROR, str_error != NULL ? str_error
                                              : "EOF in string constant");
                        }

 /* ---------- anything else is an invalid character ---------- */
[\xC0-\xF7][\x80-\xBF]+ { return text_token(ERROR, yytext);  /* one UTF-8 character */ }
.                       { return text_token(ERROR, yytext[0] ? yytext : "\\0"); }

%%
