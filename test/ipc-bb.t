#!/usr/bin/env bash

# Test IPC functions in babashka path

source "$(dirname "${BASH_SOURCE[0]}")/init"

# sh: exit code
try "bb test/call.clj sh-exit echo hello"
is "$got" "0" "sh exit 0 on success"

# sh: stdout capture
try "bb test/call.clj sh-stdout echo hello"
is "$got" "hello" "sh captures stdout"

# sh: stderr capture
try "bb test/call.clj sh-stderr sh -c 'echo error >&2'"
is "$got" "error" "sh captures stderr"

# sh: failure exit code
try "bb test/call.clj sh-exit false"
is "$got" "1" "sh exit 1 on failure"

# sh: a single command string is tokenized with quotes
try "bb test/call.clj sh-stdout \"printf '%s|' a 'b c'\""
is "$got" "a|b c|" "sh tokenizes a quoted command string"

# sh: :in string feeds stdin
try "bb test/call.clj sh-stdin cat"
is "$got" "from stdin" "sh writes :in to stdin"

# sh: :extra-env adds to the environment
try "bb test/call.clj sh-extra-env sh -c 'echo \$GLOAT_TEST'"
is "$got" "ok" "sh passes :extra-env"

# sh-out
try "bb test/call.clj sh-out echo hello"
is "$got" "hello" "sh-out returns trimmed stdout"

# shell: inherits stdout
try "bb test/call.clj shell-inherit echo hello"
is "$got" "hello" "shell inherits stdout"

# shell: dies on failure
try "bb test/call.clj shell-inherit false"
isnt "$rc" 0 "shell dies on a nonzero exit"

# shell: :continue returns the exit code
try "bb test/call.clj shell-exit false"
is "$got" "1" "shell :continue returns exit 1"

# shell: :out :string captures stdout
try "bb test/call.clj shell-stdout echo hello"
is "$got" "hello" "shell captures stdout with :out :string"

# shell: :err :string captures stderr
try "bb test/call.clj shell-stderr sh -c 'echo error >&2'"
is "$got" "error" "shell captures stderr with :err :string"

# bash-out
try "bb test/call.clj bash-out echo hello"
is "$got" "hello" "bash-out returns stdout"

# bash-out: runs through bash, so pipes work
try "bb test/call.clj bash-out 'echo hello | tr h H'"
is "$got" "Hello" "bash-out supports pipes"

done-testing
