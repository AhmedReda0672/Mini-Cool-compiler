/* Driver for Assignment 1: print one line for every token. */
#include <stdio.h>
#include <stdlib.h>
#include "tokens.h"

union token_value yylval;

static const char *token_name(int token)
{
    switch (token) {
    case VAR:    return "VAR";
    case DEF:    return "DEF";
    case RETURN: return "RETURN";
    case IF:     return "IF";
    case THEN:   return "THEN";
    case ELSE:   return "ELSE";
    case FI:     return "FI";
    case WHILE:  return "WHILE";
    case LOOP:   return "LOOP";
    case POOL:   return "POOL";
    case PRINT:  return "PRINT";
    case NOT:    return "NOT";
    case TRUE:   return "TRUE";
    case FALSE:  return "FALSE";
    case IDENT:  return "IDENT";
    case INT:    return "INT";
    case FLOAT:  return "FLOAT";
    case STRING: return "STRING";
    case ERROR:  return "ERROR";
    case EQ:     return "'=='";
    case NE:     return "'!='";
    case LE:     return "'<='";
    case GE:     return "'>='";
    default:     return NULL;          /* single-character token */
    }
}

/* Print a string in quotes, re-escaped so that it stays on one line. */
static void print_quoted(const char *s)
{
    putchar('"');
    for (; *s != '\0'; s++) {
        switch (*s) {
        case '\n': fputs("\\n", stdout);  break;
        case '\t': fputs("\\t", stdout);  break;
        case '\r': fputs("\\r", stdout);  break;
        case '"':  fputs("\\\"", stdout); break;
        case '\\': fputs("\\\\", stdout); break;
        default:   putchar(*s);
        }
    }
    putchar('"');
}

static void print_token(int token)
{
    const char *name = token_name(token);

    printf("#%d ", curr_lineno);
    if (name == NULL) {
        printf("'%c'\n", token);
        return;
    }
    fputs(name, stdout);

    if (token == IDENT || token == INT || token == FLOAT) {
        printf(" %s", yylval.text);
    } else if (token == STRING) {
        putchar(' ');
        print_quoted(yylval.text);
    } else if (token == ERROR) {
        printf(" \"%s\"", yylval.text);
    }
    putchar('\n');

    if (token == IDENT || token == INT || token == FLOAT ||
        token == STRING || token == ERROR)
        free(yylval.text);
}

int main(int argc, char **argv)
{
    int token;
    extern FILE *yyin;

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return EXIT_FAILURE;
        }
    }

    while ((token = yylex()) != 0)
        print_token(token);

    return EXIT_SUCCESS;
}
