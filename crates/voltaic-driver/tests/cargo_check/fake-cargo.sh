#!/bin/sh
# Stands in for `cargo check --message-format=short`: prints $FAKE_CARGO_STDERR
# to stderr, records its arguments and working directory, and exits
# $FAKE_CARGO_STATUS.
printf "%s %s\n" "$PWD" "$*" > "$FAKE_CARGO_LOG"
printf "%s\n" "$FAKE_CARGO_STDERR" >&2
exit "${FAKE_CARGO_STATUS:-0}"
