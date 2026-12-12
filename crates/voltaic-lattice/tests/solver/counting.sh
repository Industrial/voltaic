#!/bin/sh
answered=0
while IFS= read -r line; do
    case "$line" in
        *'|hang|'*) exec sleep 30 ;;
        '(check-sat)')
            if [ "$answered" -eq 0 ]; then echo unsat; else echo sat; fi
            answered=$((answered + 1))
            ;;
    esac
done
