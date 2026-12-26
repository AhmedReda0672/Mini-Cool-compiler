/* Token codes and the scanner interface for Assignment 1. */
#ifndef TOKENS_H
#define TOKENS_H

/* Single-character tokens use their own ASCII code, so these start at 258. */
enum token {
    VAR = 258, DEF, RETURN, IF, THEN, ELSE, FI, WHILE, LOOP, POOL,
    PRINT, NOT, TRUE, FALSE,
    IDENT, INT, FLOAT, STRING, ERROR,
    EQ, NE, LE, GE
};

union token_value {
    char *text;
};

extern union token_value yylval;
extern int curr_lineno;

int yylex(void);

#endif
