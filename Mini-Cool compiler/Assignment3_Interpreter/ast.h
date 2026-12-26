/* The syntax tree of Mini-Cool. */
#ifndef AST_H
#define AST_H

#include <stddef.h>

/* Deepest tree we accept; keeps the recursive walks from overflowing. */
#define MAX_DEPTH 3000

typedef enum {
    N_NUM, N_STR, N_BOOL, N_ID, N_OP, N_NEG,        /* expressions */
    N_VAR, N_ASSIGN, N_PRINT, N_BLOCK, N_IF, N_FOR  /* statements  */
} NodeKind;

/* Operators with two characters; one-character ones use their ASCII code. */
enum { OP_LE = 256, OP_GE, OP_EQ, OP_NE };

/*
 * Children:
 *   N_OP      a = left,  b = right
 *   N_NEG, N_VAR, N_ASSIGN, N_PRINT   a = the expression (N_VAR: may be NULL)
 *   N_BLOCK   a = statements
 *   N_IF      a = condition, b = then, c = else; has_else tells if c is used
 *   N_FOR     a = init, b = condition, c = step, d = body
 * Statements in a list are linked through 'next'.
 */
typedef struct Node {
    NodeKind     kind;
    int          line;
    int          op;
    int          has_else;
    int          depth;
    double       num;       /* N_NUM, N_BOOL        */
    char        *text;      /* N_STR, N_ID, N_VAR, N_ASSIGN */
    struct Node *a, *b, *c, *d;
    struct Node *next;
} Node;

Node       *new_node(NodeKind kind, Node *a, Node *b, Node *c, Node *d);
void        free_tree(Node *n);
void        print_tree(const Node *n, int indent);
const char *op_name(int op);
void       *checked_malloc(size_t size);

#endif
