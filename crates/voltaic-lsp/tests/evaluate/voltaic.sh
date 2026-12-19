#!/bin/sh
# Stands in for `voltaic eval` in crates/voltaic-lsp/tests/evaluate.rs, so the
# language server's half of #157 is tested without rustc: the server runs
# `<this> <log> eval --session <dir> --load <file> <name>`, and this answers
# by name in `voltaic eval`'s own output format. Every name it is asked for is
# appended to <log>, which is how a test proves a binding was never run.
log=$1
shift
file=
name=
while [ $# -gt 0 ]; do
    if [ "$1" = --load ]; then
        file=$2
        shift
    fi
    name=$1
    shift
done
printf '%s\n' "$name" >>"$log"
if grep -q '^main' "$file"; then
    echo "the document's own main was loaded" >&2
    exit 1
fi
case $name in
    LIMIT) printf '%s\n' '- : i32' '10' ;;
    total) printf '%s\n' '- : i32' '55' ;;
    first) printf '%s\n' '- : Option<i32> ! none' 'Some(3)' ;;
    parsed) printf '%s\n' '- : Result<i32, ParseIntError> ! fail ParseIntError' 'Ok(42)' ;;
    long) printf '%s\n' '- : String' "\"$(head -c 200 /dev/zero | tr '\0' x)\"" ;;
    greeting) printf '%s\n' 'hi' '- : i32 ! io' '42' ;;
    rolled) printf '%s\n' '- : u8' '4' ;;
    slow) exec sleep 30 ;;
    evaluated_*)
        if ! grep -q "^$name =" "$file"; then
            echo "$name was not hoisted into the document" >&2
            exit 1
        fi
        printf '%s\n' '- : i32' '42' ;;
    *)
        echo "the stub does not know $name" >&2
        exit 1
        ;;
esac
