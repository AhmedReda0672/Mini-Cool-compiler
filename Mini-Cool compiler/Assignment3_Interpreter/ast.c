/* Building, printing and freeing the syntax tree. */
#include <stdio.h>
#include <stdlib.h>
#include "ast.h"

extern int curr_lineno;

void *checked_malloc(size_t size)
{
    void *p = malloc(size);
    if (p == NULL) {
        printf("#%d runtime error: out of memory\n", curr_lineno);
        exit(EXIT_FAILURE);
    }
    return p;
}

/* Depth of the deepest node in a list of siblings. */
static int list_depth(const Node *n)
{
    int max = 0;
    for (; n != NULL; n = n->next)
        if (n->depth > max)
            max = n->depth;
    return max;
}

Node *new_node(NodeKind kind, Node *a, Node *b, Node *c, Node *d)
{
    Node *children[4];
    Node *n = checked_malloc(sizeof *n);
    int i;

    n->kind = kind;
    n->line = curr_lineno;
    n->op = 0;
    n->has_else = 0;
    n->depth = 1;
    n->num = 0;
    n->text = NULL;
    n->a = a;
    n->b = b;
    n->c = c;
    n->d = d;
    n->next = NULL;

    children[0] = a;
    children[1] = b;
    children[2] = c;
    children[3] = d;
    for (i = 0; i < 4; i++) {
        int depth = list_depth(children[i]) + 1;
        if (depth > n->depth)
            n->depth = depth;
    }
    return n;
}

void free_tree(Node *n)
{
    while (n != NULL) {                 /* loop over the list, recurse down */
        Node *next = n->next;
        free_tree(n->a);
        free_tree(n->b);
        free_tree(n->c);
        free_tree(n->d);
        free(n->text);
        free(n);
        n = next;
    }
}

const char *op_name(int op)
{
    switch (op) {
    case '+':   return "+";
    case '-':   return "-";
    case '*':   return "*";
    case '/':   return "/";
    case '%':   return "%";
    case '<':   return "<";
    case '>':   return ">";
    case OP_LE: return "<=";
    case OP_GE: return ">=";
    case OP_EQ: return "==";
    case OP_NE: return "!=";
    default:    return "?";
    }
}

/* One line that starts at the given indentation. */
static void line(int indent, const char *text)
{
    printf("%*s%s\n", indent, "", text);
}

/* A STR node is kept on one line by escaping special characters. */
static void print_string(const char *s)
{
    fputs("STR \"", stdout);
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
    puts("\"");
}

/* A label such as COND followed by its part, one level deeper. */
static void print_part(const char *label, const Node *part, int indent)
{
    line(indent, label);
    print_tree(part, indent + 2);
}

/* Print a node, and every node after it in its list. */
void print_tree(const Node *n, int indent)
{
    for (; n != NULL; n = n->next) {
        printf("%*s", indent, "");
        switch (n->kind) {
        case N_NUM:    printf("NUM %g\n", n->num);                       break;
        case N_STR:    print_string(n->text);                            break;
        case N_BOOL:   printf("BOOL %s\n", n->num ? "true" : "false");   break;
        case N_ID:     printf("ID %s\n", n->text);                       break;
        case N_OP:     printf("OP %s\n", op_name(n->op));                break;
        case N_NEG:    puts("NEG");                                      break;
        case N_VAR:    printf("VAR %s\n", n->text);                      break;
        case N_ASSIGN: printf("ASSIGN %s\n", n->text);                   break;
        case N_PRINT:  puts("PRINT");                                    break;
        case N_BLOCK:  puts("BLOCK");                                    break;
        case N_IF:     puts("IF");                                       break;
        case N_FOR:    puts("FOR");                                      break;
        }

        if (n->kind == N_IF) {
            print_part("COND", n->a, indent + 2);
            print_part("THEN", n->b, indent + 2);
            if (n->has_else)
                print_part("ELSE", n->c, indent + 2);
        } else if (n->kind == N_FOR) {
            print_part("INIT", n->a, indent + 2);
            print_part("COND", n->b, indent + 2);
            print_part("STEP", n->c, indent + 2);
            print_part("BODY", n->d, indent + 2);
        } else {
            print_tree(n->a, indent + 2);
            print_tree(n->b, indent + 2);
        }
    }
}
