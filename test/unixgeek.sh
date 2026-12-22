#!/bin/sh
#
# UnixGeek.sh V2
# Advanced Unix / POSIX Shell Compatibility Tester
#
# Linux / Unix / macOS / BSD / UnionX
#
# Output: /teskresult.txt
#
# WARNING:
# Toy Linux, incomplete Unix simulators,
# and experimental shells may fail to execute.
#
# In such environments, /teskresult.txt
# may not be generated or may be incomplete.
#
# Missing output does NOT mean 0% compatibility.
#
# This is NOT an official POSIX certification.
#

REPORT=/teskresult.txt

if ! ( : > "$REPORT" ) 2>/dev/null; then
    echo "ERROR: Cannot create /teskresult.txt" >&2
    echo "Root permission may be required." >&2
    exit 2
fi

{
    echo "======================================"
    echo "       UnixGeek.sh V2"
    echo "======================================"
    echo "Advanced Unix Compatibility Test"
    echo ""
    echo "System:"
    uname -a
    echo ""
    echo "Shell: ${SHELL:-unknown}"
    echo ""
    echo "WARNING:"
    echo "Toy Linux may not generate results."
    echo "This is not POSIX certification."
    echo "======================================"
} >> "$REPORT"

PASS=0
FAIL=0
SKIP=0
TOTAL=0

check() {
    TOTAL=$((TOTAL+1))

    NAME=$1
    EXPECT=$2
    CODE=$3

    ACTUAL=$(sh -c "$CODE" 2>/dev/null)
    STATUS=$?

    if [ "$STATUS" -eq 0 ] &&
       [ "$ACTUAL" = "$EXPECT" ]; then

        PASS=$((PASS+1))

        printf '%03d [PASS] %s\n' \
          "$TOTAL" "$NAME" >> "$REPORT"

    else

        FAIL=$((FAIL+1))

        printf '%03d [FAIL] %s\n' \
          "$TOTAL" "$NAME" >> "$REPORT"

        printf ' Expected: <%s>\n' \
          "$EXPECT" >> "$REPORT"

        printf ' Actual:   <%s>\n' \
          "$ACTUAL" >> "$REPORT"

        printf ' Exit: %s\n' \
          "$STATUS" >> "$REPORT"
    fi
}

section() {
    echo "" >> "$REPORT"
    echo "======================================" >> "$REPORT"
    echo "$1" >> "$REPORT"
    echo "======================================" >> "$REPORT"
}

WORK=${TMPDIR:-/tmp}/unixgeek_v2_$$

if ! mkdir "$WORK" 2>/dev/null; then
    echo "Cannot create test directory" >> "$REPORT"
    exit 3
fi

trap 'rm -rf "$WORK"' 0

cd "$WORK" || exit 3

# ======================================
# SECTION 1: SHELL BASICS
# ======================================

section "01 - Shell Basics"

check "simple command" "OK" \
  'printf OK'

check "semicolon" "AB" \
  'printf A; printf B'

check "AND success" "YES" \
  'true && printf YES'

check "AND failure" "YES" \
  'false && printf NO; printf YES'

check "OR success" "YES" \
  'true || printf NO; printf YES'

check "OR fallback" "YES" \
  'false || printf YES'

check "if true" "YES" \
  'if true; then printf YES; fi'

check "if false" "YES" \
  'if false; then printf NO; else printf YES; fi'

check "elif" "YES" \
  'if false; then :; elif true; then printf YES; fi'

check "case" "YES" \
  'case abc in a*) printf YES;; esac'

check "case alternatives" "YES" \
  'case b in a|b) printf YES;; esac'

check "for loop" "123" \
  'for i in 1 2 3; do printf %s "$i"; done'

check "while loop" "012" \
  'i=0; while [ "$i" -lt 3 ]; do printf %s "$i"; i=$((i+1)); done'

check "until loop" "012" \
  'i=0; until [ "$i" -eq 3 ]; do printf %s "$i"; i=$((i+1)); done'

check "function" "YES" \
  'f() { printf YES; }; f'

check "function arguments" "B" \
  'f() { printf %s "$2"; }; f A B'

check "subshell" "innerouter" \
  'X=outer; (X=inner; printf %s "$X"); printf %s "$X"'

check "brace group" "AB" \
  '{ printf A; printf B; }'

check "negation" "YES" \
  '! false && printf YES'

check "exit status" "1" \
  'false; printf %s "$?"'

# ======================================
# SECTION 2: ARITHMETIC
# ======================================

section "02 - Arithmetic Expansion"

# 200 arithmetic checks:
# 50 additions
# 50 subtractions
# 50 multiplications
# 50 divisions

i=1

while [ "$i" -le 50 ]; do

    A=$i
    B=2

    EXPECT=$((A+B))

    check "addition $i" "$EXPECT" \
      "printf %s \$(( $A + $B ))"

    EXPECT=$((A-B))

    check "subtraction $i" "$EXPECT" \
      "printf %s \$(( $A - $B ))"

    EXPECT=$((A*B))

    check "multiplication $i" "$EXPECT" \
      "printf %s \$(( $A * $B ))"

    EXPECT=$((A/B))

    check "division $i" "$EXPECT" \
      "printf %s \$(( $A / $B ))"

    i=$((i+1))
done

# ======================================
# SECTION 3: ARITHMETIC OPERATORS
# ======================================

section "03 - Arithmetic Operators"

check "precedence" "14" \
  'printf %s "$((2+3*4))"'

check "parentheses" "20" \
  'printf %s "$(((2+3)*4))"'

check "modulo" "1" \
  'printf %s "$((10%3))"'

check "negative number" "-5" \
  'printf %s "$((-10+5))"'

check "comparison equal" "1" \
  'printf %s "$((5==5))"'

check "comparison unequal" "1" \
  'printf %s "$((5!=4))"'

check "comparison greater" "1" \
  'printf %s "$((5>4))"'

check "comparison less" "1" \
  'printf %s "$((4<5))"'

check "logical AND" "1" \
  'printf %s "$((1&&1))"'

check "logical OR" "1" \
  'printf %s "$((0||1))"'

check "logical NOT" "1" \
  'printf %s "$((!0))"'

check "bitwise AND" "2" \
  'printf %s "$((6&3))"'

check "bitwise OR" "7" \
  'printf %s "$((6|3))"'

check "bitwise XOR" "5" \
  'printf %s "$((6^3))"'

check "left shift" "8" \
  'printf %s "$((1<<3))"'

check "right shift" "2" \
  'printf %s "$((8>>2))"'

check "ternary" "YES" \
  'X=$((1?1:0)); [ "$X" -eq 1 ] && printf YES'

# ======================================
# SECTION 4: VARIABLES
# ======================================

section "04 - Variables"

check "variable assignment" "hello" \
  'X=hello; printf %s "$X"'

check "empty variable" "YES" \
  'X=; [ -z "$X" ] && printf YES'

check "unset variable" "YES" \
  'X=hello; unset X; [ -z "${X:-}" ] && printf YES'

check "default value" "fallback" \
  'unset X; printf %s "${X:-fallback}"'

check "assign default" "new" \
  'unset X; : "${X:=new}"; printf %s "$X"'

check "alternate value" "YES" \
  'X=hello; printf %s "${X:+YES}"'

check "string length" "6" \
  'X=abcdef; printf %s "${#X}"'

check "prefix removal" "def" \
  'X=abcdef; printf %s "${X#abc}"'

check "suffix removal" "abc" \
  'X=abcdef; printf %s "${X%def}"'

check "long prefix removal" "def" \
  'X=abcabc; printf %s "${X##abc}"'

check "long suffix removal" "abc" \
  'X=abcabc; printf %s "${X%%abc}"'

check "command substitution" "YES" \
  'printf %s "$(printf YES)"'

check "nested substitution" "YES" \
  'printf %s "$(printf %s "$(printf YES)")"'

check "backtick substitution" "YES" \
  'printf %s "`printf YES`"'

check "environment isolation" "unset" \
  'X=parent; sh -c '"'"'printf %s "${X:-unset}"'"'"''

check "environment inheritance" "parent" \
  'X=parent; export X; sh -c '"'"'printf %s "$X"'"'"''

# ======================================
# SECTION 5: REDIRECTION
# ======================================

section "05 - Redirection"

check "stdout redirect" "YES" \
  'printf YES > out; cat out'

check "append redirect" "AB" \
  'printf A > out; printf B >> out; cat out'

check "stdin redirect" "YES" \
  'printf YES > in; cat < in'

check "stderr redirect" "YES" \
  '(printf YES >&2) 2>err; cat err'

check "FD3 redirect" "YES" \
  'sh -c "printf YES >&3" 3>fd3; cat fd3'

check "pipeline" "YES" \
  'printf YES | cat'

check "pipeline exit" "0" \
  'false | true; printf %s "$?"'

check "command group redirect" "AB" \
  '{ printf A; printf B; } > group; cat group'

check "here document" "YES" \
  'cat <<EOF
YES
EOF'

check "stderr to stdout" "YES" \
  'printf YES >&2' 

# ======================================
# SECTION 6: FILESYSTEM
# ======================================

section "06 - Filesystem"

check "file create" "YES" \
  'printf YES > file; cat file'

check "file copy" "YES" \
  'printf YES > src; cp src dst; cat dst'

check "file move" "YES" \
  'printf YES > src; mv src dst; cat dst'

check "file delete" "YES" \
  'touch deletefile; rm deletefile; [ ! -e deletefile ] && printf YES'

check "directory create" "YES" \
  'mkdir dir; [ -d dir ] && printf YES'

check "directory remove" "YES" \
  'mkdir dir; rmdir dir; [ ! -d dir ] && printf YES'

check "symlink" "YES" \
  'printf YES > target; ln -s target link; cat link'

check "hardlink" "YES" \
  'printf YES > target; ln target hard; rm target; cat hard'

check "chmod" "YES" \
  'touch perm; chmod 600 perm; ls -l perm | grep "^-rw-------" >/dev/null && printf YES'

check "umask" "YES" \
  'umask 077; touch mask; ls -l mask | grep "^-rw-------" >/dev/null && printf YES'

check "file exists" "YES" \
  'touch exists; [ -e exists ] && printf YES'

check "directory exists" "YES" \
  'mkdir existsdir; [ -d existsdir ] && printf YES'

check "file readable" "YES" \
  'touch readable; [ -r readable ] && printf YES'

check "file writable" "YES" \
  'touch writable; [ -w writable ] && printf YES'

check "file size" "YES" \
  'printf ABC > sized; [ -s sized ] && printf YES'

# ======================================
# SECTION 7: UNIX UTILITIES
# ======================================

section "07 - Unix Utilities"

check "cat" "YES" \
  'printf YES | cat'

check "grep" "YES" \
  'printf "NO\nYES\n" | grep "^YES$"'

check "sed" "YES" \
  'printf NO | sed "s/NO/YES/"'

check "awk" "B" \
  'printf "A B\n" | awk '"'"'{print $2}'"'"''

check "sort" "AB" \
  'printf "B\nA\n" | sort | tr -d "\n"'

check "wc" "3" \
  'printf abc | wc -c | tr -d " "'

check "head" "A" \
  'printf "A\nB\n" | head -n 1'

check "tail" "B" \
  'printf "A\nB\n" | tail -n 1'

check "cut" "B" \
  'printf "A:B\n" | cut -d : -f 2'

check "basename" "file" \
  'basename /tmp/file'

check "dirname" "/tmp" \
  'dirname /tmp/file'

check "printf" "YES" \
  'printf YES'

check "true" "YES" \
  'true && printf YES'

check "false" "YES" \
  'false || printf YES'

# ======================================
# SECTION 8: PROCESSES
# ======================================

section "08 - Processes"

check "subshell exit" "YES" \
  '(exit 7); printf YES'

check "background wait" "0" \
  'sleep 1 & wait; printf %s "$?" | tail -n 1'

check "trap EXIT" "TRAPPED" \
  'sh -c '"'"'trap "printf TRAPPED" 0'"'"''

check "process PID" "YES" \
  '[ "$$" -gt 0 ] && printf YES'

check "wait exit status" "0" \
  'sleep 1 & wait; printf %s "$?" | tail -n 1'

# ======================================
# SECTION 9: ADVANCED SHELL
# ======================================

section "09 - Advanced Shell"

check "read builtin" "YES" \
  'printf "YES\n" | (IFS= read -r X; printf %s "$X")'

check "shift arguments" "B" \
  'set -- A B; shift; printf %s "$1"'

check "positional count" "3" \
  'set -- A B C; printf %s "$#"'

check "quoted arguments" "2" \
  'set -- "A B" C; printf %s "$#"'

check "glob matching" "YES" \
  'touch geek_glob_one; set -- geek_glob_*; [ "$1" = geek_glob_one ] && printf YES'

check "case wildcard" "YES" \
  'case abc in a*) printf YES;; esac'

check "test numeric" "YES" \
  '[ 10 -gt 5 ] && printf YES'

check "test string" "YES" \
  '[ abc = abc ] && printf YES'

check "test not equal" "YES" \
  '[ abc != def ] && printf YES'

check "test empty" "YES" \
  '[ -z "" ] && printf YES'

check "test nonempty" "YES" \
  '[ -n abc ] && printf YES'

# ======================================
# FINAL REPORT
# ======================================

section "FINAL RESULTS"

{
    echo "Total tests: $TOTAL"
    echo "PASS: $PASS"
    echo "FAIL: $FAIL"
    echo "SKIP: $SKIP"

    if [ "$TOTAL" -gt 0 ]; then
        RATE=$((PASS*100/TOTAL))
        echo "Sample success rate: ${RATE}%"
    fi

    echo ""
    echo "IMPORTANT:"
    echo "This is NOT official POSIX certification."
    echo "The result only describes tested behavior."
    echo ""
    echo "Toy Linux and incomplete simulators"
    echo "may produce no result or incomplete output."
    echo ""
    echo "UnixGeek.sh V2 completed."
} >> "$REPORT"

echo ""
echo "======================================"
echo "UnixGeek.sh V2 completed"
echo "======================================"
echo "PASS: $PASS"
echo "FAIL: $FAIL"
echo "SKIP: $SKIP"
echo "TOTAL: $TOTAL"
echo ""
echo "Report: $REPORT"