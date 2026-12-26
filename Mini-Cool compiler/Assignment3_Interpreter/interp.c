/*
 * The interpreter: eval() for expressions, exec() for statements and one
 * global symbol table. All type checks are done here.
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "interp.h"

/* A value is a number or a string. A string value owns its memory. */
typedef struct {
    int    is_string;
    double num;
    char  *str;
} Value;

typedef struct {
    const char *name;       /* points into the syntax tree */
    Value       value;
} Symbol;

static Symbol *symbols = NULL;
static size_t  symbol_count = 0;
static size_t  symbol_capacity = 0;

static void runtime_error(int line, const char *message, const char *detail)
{
    printf("#%d runtime error: %s%s\n", line, message, detail);
    exit(EXIT_FAILURE);
}

static Value number(double x)
{
    Value v = { 0, 0, NULL };
    v.num = x;
    return v;
}

/* A new string value: the concatenation of s and t. */
static Value string(const char *s, const char *t)
{
    Value v = { 1, 0, NULL };
    size_t ls = strlen(s), lt = strlen(t);

    v.str = checked_malloc(ls + lt + 1);
    memcpy(v.str, s, ls);
    memcpy(v.str + ls, t, lt + 1);
    return v;
}

static void release(Value v)
{
    if (v.is_string)
        free(v.str);
}

/* ---------- symbol table ---------- */

static Symbol *find(const char *name)
{
    size_t i;
    for (i = 0; i < symbol_count; i++)
        if (strcmp(symbols[i].name, name) == 0)
            return &symbols[i];
    return NULL;
}

static Symbol *lookup(const Node *n)
{
    Symbol *s = find(n->text);
    if (s == NULL)
        runtime_error(n->line, "undeclared variable ", n->text);
    return s;
}

static void declare(const Node *n, Value value)
{
    if (find(n->text) != NULL)
        runtime_error(n->line, "already declared ", n->text);

    if (symbol_count == symbol_capacity) {
        symbol_capacity = symbol_capacity ? symbol_capacity * 2 : 16;
        symbols = realloc(symbols, symbol_capacity * sizeof *symbols);
        if (symbols == NULL)
            runtime_error(n->line, "out of memory", "");
    }
    symbols[symbol_count].name = n->text;
    symbols[symbol_count].value = value;
    symbol_count++;
}

void free_symbols(void)
{
    size_t i;
    for (i = 0; i < symbol_count; i++)
        release(symbols[i].value);
    free(symbols);
    symbols = NULL;
    symbol_count = symbol_capacity = 0;
}

/* ---------- expressions ---------- */

static Value eval(const Node *n);

static Value eval_operator(const Node *n)
{
    Value left = eval(n->a);
    Value right = eval(n->b);
    double x, y, result = 0;

    if (n->op == '+' && left.is_string && right.is_string) {
        Value joined = string(left.str, right.str);
        release(left);
        release(right);
        return joined;
    }
    if (left.is_string || right.is_string)
        runtime_error(n->line, "bad operands for ", op_name(n->op));

    x = left.num;
    y = right.num;
    if ((n->op == '/' || n->op == '%') && y == 0)
        runtime_error(n->line, "division by zero", "");

    switch (n->op) {
    case '+':   result = x + y;       break;
    case '-':   result = x - y;       break;
    case '*':   result = x * y;       break;
    case '/':   result = x / y;       break;
    case '%':   result = fmod(x, y);  break;
    case '<':   result = x < y;       break;
    case '>':   result = x > y;       break;
    case OP_LE: result = x <= y;      break;
    case OP_GE: result = x >= y;      break;
    case OP_EQ: result = x == y;      break;
    case OP_NE: result = x != y;      break;
    }
    return number(result);
}

static Value eval(const Node *n)
{
    switch (n->kind) {
    case N_NUM:
    case N_BOOL:
        return number(n->num);
    case N_STR:
        return string(n->text, "");
    case N_ID: {
        Symbol *s = lookup(n);
        return s->value.is_string ? string(s->value.str, "") : s->value;
    }
    case N_NEG: {
        Value v = eval(n->a);
        if (v.is_string)
            runtime_error(n->line, "bad operands for ", "-");
        return number(-v.num);
    }
    default:
        return eval_operator(n);
    }
}

/* The value of an if or for condition. */
static int is_true(const Node *statement, const Node *condition)
{
    Value v = eval(condition);
    if (v.is_string)
        runtime_error(statement->line, "condition is not a number", "");
    return v.num != 0;
}

/* ---------- statements ---------- */

static void exec(const Node *n)
{
    switch (n->kind) {
    case N_VAR:
        declare(n, n->a != NULL ? eval(n->a) : number(0));
        break;
    case N_ASSIGN: {
        Value v = eval(n->a);
        Symbol *s = lookup(n);
        release(s->value);
        s->value = v;
        break;
    }
    case N_PRINT: {
        Value v = eval(n->a);
        if (v.is_string)
            printf("%s\n", v.str);
        else
            printf("%g\n", v.num);
        release(v);
        break;
    }
    case N_BLOCK:
        exec_list(n->a);
        break;
    case N_IF:
        exec_list(is_true(n, n->a) ? n->b : n->c);
        break;
    case N_FOR:
        for (exec(n->a); is_true(n, n->b); exec(n->c))
            exec_list(n->d);
        break;
    default:
        break;              /* expression nodes are never executed */
    }
}

void exec_list(const Node *n)
{
    for (; n != NULL; n = n->next)
        exec(n);
}
