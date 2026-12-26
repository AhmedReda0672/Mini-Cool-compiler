/*
 * Mini-Cool interpreter (Assignment 3).
 * The parser builds a syntax tree. If there were no errors, main() prints
 * the tree and then runs the program.
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include "ast.h"
#include "interp.h"

/* room for long programs: the statement list is right-recursive */
#define YYMAXDEPTH 1000000

extern int curr_lineno;
int yylex(void);

static int   error_count = 0;
static int   too_deep = 0;
static Node *root = NULL;

static void  yyerror(const char *msg);
static int   next_token(void);
static Node *limit(Node *n);
static Node *leaf(NodeKind kind, char *text);
static Node *number(double value, NodeKind kind);
static Node *binary(int op, Node *left, Node *right);

/* the parser reads its tokens through next_token() */
#define yylex next_token
%}

%code requires {
#include "ast.h"
}

%union {
    char *text;
    Node *node;
}

%token VAR DEF RETURN IF THEN ELSE FI WHILE LOOP POOL PRINT NOT TRUE FALSE FOR
%token <text> IDENT INT FLOAT STRING ERROR

%type <node> stmts stmt assign expr

/* lowest precedence first */
%nonassoc '<' LE '>' GE EQ NE
%left '+' '-'
%left '*' '/' '%'
%precedence UMINUS

%destructor { free($$); }      <text>
%destructor { free_tree($$); } <node>

%%

program
    : stmts                     { root = $1; }
    ;

/* right-recursive; a NULL statement (after an error) is skipped */
stmts
    : %empty                    { $$ = NULL; }
    | stmt stmts                {
                                    if ($1 != NULL) {
                                        $1->next = $2;
                                        $$ = $1;
                                    } else {
                                        $$ = $2;
                                    }
                                }
    ;

stmt
    : VAR IDENT ';'             { $$ = leaf(N_VAR, $2); }
    | VAR IDENT '=' expr ';'    { $$ = limit(new_node(N_VAR, $4, NULL, NULL, NULL));
                                  if ($$) $$->text = $2; else free($2); }
    | assign ';'                { $$ = $1; }
    | PRINT '(' expr ')' ';'    { $$ = limit(new_node(N_PRINT, $3, NULL, NULL, NULL)); }
    | IF expr THEN stmts FI     { $$ = limit(new_node(N_IF, $2, $4, NULL, NULL)); }
    | IF expr THEN stmts ELSE stmts FI
                                { $$ = limit(new_node(N_IF, $2, $4, $6, NULL));
                                  if ($$) $$->has_else = 1; }
    | FOR assign ';' expr ';' assign LOOP stmts POOL
                                { $$ = limit(new_node(N_FOR, $2, $4, $6, $8)); }
    | '{' stmts '}'             { $$ = limit(new_node(N_BLOCK, $2, NULL, NULL, NULL)); }
    | error ';'                 { $$ = NULL; }
    ;

/* an assignment without ';', so that 'for' can use it too */
assign
    : IDENT '=' expr            { $$ = limit(new_node(N_ASSIGN, $3, NULL, NULL, NULL));
                                  if ($$) $$->text = $1; else free($1); }
    ;

expr
    : INT                       { $$ = number(strtod($1, NULL), N_NUM); free($1); }
    | FLOAT                     { $$ = number(strtod($1, NULL), N_NUM); free($1); }
    | STRING                    { $$ = leaf(N_STR, $1); }
    | IDENT                     { $$ = leaf(N_ID, $1); }
    | TRUE                      { $$ = number(1, N_BOOL); }
    | FALSE                     { $$ = number(0, N_BOOL); }
    | '(' expr ')'              { $$ = $2; }
    | '-' expr %prec UMINUS     { $$ = limit(new_node(N_NEG, $2, NULL, NULL, NULL)); }
    | expr '+' expr             { $$ = binary('+', $1, $3); }
    | expr '-' expr             { $$ = binary('-', $1, $3); }
    | expr '*' expr             { $$ = binary('*', $1, $3); }
    | expr '/' expr             { $$ = binary('/', $1, $3); }
    | expr '%' expr             { $$ = binary('%', $1, $3); }
    | expr '<' expr             { $$ = binary('<', $1, $3); }
    | expr LE expr              { $$ = binary(OP_LE, $1, $3); }
    | expr '>' expr             { $$ = binary('>', $1, $3); }
    | expr GE expr              { $$ = binary(OP_GE, $1, $3); }
    | expr EQ expr              { $$ = binary(OP_EQ, $1, $3); }
    | expr NE expr              { $$ = binary(OP_NE, $1, $3); }
    ;

%%

#undef yylex

/* Reject trees that are too deep to walk recursively. */
static Node *limit(Node *n)
{
    if (n->depth <= MAX_DEPTH)
        return n;
    if (!too_deep) {
        printf("#%d error: program is nested too deeply\n", curr_lineno);
        error_count++;
        too_deep = 1;
    }
    free_tree(n);
    return NULL;
}

static Node *leaf(NodeKind kind, char *text)
{
    Node *n = new_node(kind, NULL, NULL, NULL, NULL);
    n->text = text;
    return n;
}

static Node *number(double value, NodeKind kind)
{
    Node *n = new_node(kind, NULL, NULL, NULL, NULL);
    n->num = value;
    return n;
}

static Node *binary(int op, Node *left, Node *right)
{
    Node *n = new_node(N_OP, left, right, NULL, NULL);
    n->op = op;
    return limit(n);
}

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

    if (error_count > 0) {
        printf("errors: %d\n", error_count);
        free_tree(root);
        return EXIT_FAILURE;
    }

    print_tree(root, 0);
    puts("---");
    exec_list(root);

    free_symbols();
    free_tree(root);
    return EXIT_SUCCESS;
}
