var total = 3 + 4 * 2;
var empty;
total = (total - 1) / 2 % 3;
if total > 10 then
  print("big");
else
  total = total * 2;
  print(total);
fi
{
  var t = (total - 1) / 2;
  print(t);
}
if true then fi
{ }
IF false THEN PRINT(1.5); FI
if total >= 1 then
  if total <= 5 then
    { { print(total == 2); } }
  else
    print(total != 3);
  fi
fi
var a = 1 + 2 * 3;
var b = a - a - a;
var c = (a - b) * a < 10;
