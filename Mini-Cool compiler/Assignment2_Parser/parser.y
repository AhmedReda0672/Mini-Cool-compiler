/*
 * Mini-Cool parser (Assignment 2).
 * Prints the kind of every statement it recognizes, reports syntax and
 * lexical errors, recovers at the next ';' and prints the error count.
 */
%{
#include <stdio.h>
#include <stdlib.h>

extern int curr_lineno;
int yylex(void);

static int error_count = 0;

static void yyerror(const char *msg);
static int  next_token(void);

/* the parser reads its tokens through next_token() */
#define yylex next_token
%}

%union {
    char *text;
}

%token VAR DEF RETURN IF THEN ELSE FI WHILE LOOP POOL PRINT NOT TRUE FALSE
%token <text> IDENT INT FLOAT STRING ERROR

/* lowest precedence first */
%nonassoc '<' LE '>' GE EQ NE
%left '+' '-'
%left '*' '/' '%'

%destructor { free($$); } <text>

%%

program
    : stmts
    ;

stmts
    : %empty
    | stmts stmt
    ;

stmt
    : VAR IDENT ';'                       { printf("VAR %s\n", $2); free($2); }
    | VAR IDENT '=' expr ';'              { printf("VAR %s\n", $2); free($2); }
    | IDENT '=' expr ';'                  { printf("ASSIGN %s\n", $1); free($1); }
    | PRINT '(' expr ')' ';'              { printf("PRINT\n"); }
    | IF expr THEN stmts FI               { printf("IF\n"); }
    | IF expr THEN stmts ELSE stmts FI    { printf("IF\n"); }
    | '{' stmts '}'                       { printf("BLOCK\n"); }
    | error ';'
    ;

expr
    : INT                   { free($1); }
    | FLOAT                 { free($1); }
    | STRING                { free($1); }
    | IDENT                 { free($1); }
    | TRUE
    | FALSE
    | '(' expr ')'
    | expr '+' expr
    | expr '-' expr
    | expr '*' expr
    | expr '/' expr
    | expr '%' expr
    | expr '<' expr
    | expr LE expr
    | expr '>' expr
    | expr GE expr
    | expr EQ expr
    | expr NE expr
    ;

%%

#undef yylex

/* Report lexical errors here, so that the grammar never sees them. */
static int next_token(void)
{
    int token;

    while ((token = yylex()) == ERROR) {
        printf("#%d ERROR \"%s\"\n", curr_lineno, yylval.text);
        free(yylval.text);
        error_count++;
    }
    return token;
}

static void yyerror(const char *msg)
{
    (void)msg;                     /* the required message is fixed */
    printf("#%d syntax error\n", curr_lineno);
    error_count++;
}

int main(int argc, char **argv)
{
    extern FILE *yyin;

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return EXIT_FAILURE;
        }
    }

    yyparse();
    printf("errors: %d\n", error_count);
    return error_count == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
