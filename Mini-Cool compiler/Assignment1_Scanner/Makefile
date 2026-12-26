CC     = gcc
CFLAGS = -std=gnu99 -Wall -Wextra -O2

scanner: lex.yy.c main.c tokens.h
	$(CC) $(CFLAGS) -o scanner lex.yy.c main.c

lex.yy.c: scanner.l tokens.h
	flex scanner.l

test: scanner
	./scanner tests/test.cl

clean:
	rm -f scanner lex.yy.c
