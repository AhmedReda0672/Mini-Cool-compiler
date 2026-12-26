/* Running a Mini-Cool program by walking its syntax tree. */
#ifndef INTERP_H
#define INTERP_H

#include "ast.h"

/* Execute a list of statements. Stops the process on a runtime error. */
void exec_list(const Node *n);

/* Release the symbol table. */
void free_symbols(void);

#endif
