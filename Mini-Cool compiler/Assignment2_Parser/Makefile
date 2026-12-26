CC     = gcc
CFLAGS = -std=gnu99 -Wall -Wextra -O2

parser: parser.tab.c lex.yy.c
	$(CC) $(CFLAGS) -o parser parser.tab.c lex.yy.c

parser.tab.c parser.tab.h: parser.y
	bison -d -Wall -Werror parser.y

lex.yy.c: scanner.l parser.tab.h
	flex scanner.l

test: parser
	-./parser tests/good.cl
	-./parser tests/bad.cl

clean:
	rm -f parser parser.tab.c parser.tab.h lex.yy.c
