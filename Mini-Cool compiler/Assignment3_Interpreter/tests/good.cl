// every statement kind and every operator
var total = 0;
var empty;
var i;
var j;
var name = "Mini" + "-" + "Cool";
print(name);
print(empty);
// a for inside a for: a small multiplication table
for i = 1; i <= 3; i = i + 1 loop
  for j = 1; j <= 3; j = j + 1 loop
    print(i * j);
  pool
  if i == 2 then
    print("middle row");
  fi
pool
// the body of this loop never runs
for i = 10; i < 0; i = i + 1 loop
  print("never");
pool
for i = 0; i < 2; i = i + 1 loop pool
{ }
if true then else print("no"); fi
if false then print("no"); else print("else part"); fi
{ total = 10 - 4 - 3; print(total); }
print(7 / 2);
print(7 % 2);
print(-2 * 3);
print(1 + 2 * 3);
print((1 + 2) * 3);
print(- -5);
print(2.5 + 0.25);
print(1 < 2);
print(2 <= 1);
print(3 > 2);
print(3 >= 4);
print(5 == 5);
print(5 != 5);
IF total > 0 THEN PRINT("upper case keywords"); FI
