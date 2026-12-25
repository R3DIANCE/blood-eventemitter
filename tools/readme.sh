#!/bin/sh
# Runs the first program of a README in the current project and compares what it prints with the
# text block below it: readme.sh README.md
set -eu
awk '/^```blood$/ && !n { n = 1; next } /^```$/ && n == 1 { exit } n == 1' "$1" > main.blood
awk '/^```text$/ { n = 1; next } /^```$/ && n { exit } n' "$1" > want.txt
"${BLOOD_EXE:-blood}" run app.main | tr -d '\r' > got.txt
diff want.txt got.txt
