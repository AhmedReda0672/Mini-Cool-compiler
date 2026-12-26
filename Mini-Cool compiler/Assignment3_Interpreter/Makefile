CC     = gcc
CFLAGS = -std=gnu99 -Wall -Wextra -O2
SRC    = parser.tab.c lex.yy.c ast.c interp.c

parser: $(SRC) ast.h interp.h
	$(CC) $(CFLAGS) -o parser $(SRC) -lm

parser.tab.c parser.tab.h: parser.y ast.h
	bison -d -Wall -Werror parser.y

lex.yy.c: scanner.l parser.tab.h
	flex scanner.l

test: parser
	sh tests/run_tests.sh

clean:
	rm -f parser parser.tab.c parser.tab.h lex.yy.c
