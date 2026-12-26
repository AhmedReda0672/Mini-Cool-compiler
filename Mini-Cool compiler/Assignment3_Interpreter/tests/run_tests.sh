#!/bin/sh
# Compare the output of every tests/*.cl with its .expected file.
fail=0
for t in tests/*.cl; do
    if ./parser < "$t" | diff - "${t%.cl}.expected" > /dev/null; then
        echo "PASS $t"
    else
        echo "FAIL $t"; fail=1
    fi
done
exit $fail
