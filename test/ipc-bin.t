#!/usr/bin/env bash

# Test IPC functions in compiled binary path

source "$(dirname "${BASH_SOURCE[0]}")/init"

# sh: exit code
try "test/call sh-exit echo hello"
is "$got" "0" "sh exit 0 on success"

# sh: stdout capture
try "test/call sh-stdout echo hello"
is "$got" "hello" "sh captures stdout"

# sh: stderr capture
try "test/call sh-stderr sh -c 'echo error >&2'"
is "$got" "error" "sh captures stderr"

# sh: failure exit code
try "test/call sh-exit false"
is "$got" "1" "sh exit 1 on failure"

# sh: a single command string is tokenized with quotes
try "test/call sh-stdout \"printf '%s|' a 'b c'\""
is "$got" "a|b c|" "sh tokenizes a quoted command string"

# sh: :in string feeds stdin
try "test/call sh-stdin cat"
is "$got" "from stdin" "sh writes :in to stdin"

# sh: :extra-env adds to the environment
try "test/call sh-extra-env sh -c 'echo \$GLOAT_TEST'"
is "$got" "ok" "sh passes :extra-env"

# sh-out
try "test/call sh-out echo hello"
is "$got" "hello" "sh-out returns trimmed stdout"

# shell: inherits stdout
try "test/call shell-inherit echo hello"
is "$got" "hello" "shell inherits stdout"

# shell: dies on failure
try "test/call shell-inherit false"
isnt "$rc" 0 "shell dies on a nonzero exit"

# shell: :continue returns the exit code
try "test/call shell-exit false"
is "$got" "1" "shell :continue returns exit 1"

# shell: :out :string captures stdout
try "test/call shell-stdout echo hello"
is "$got" "hello" "shell captures stdout with :out :string"

# shell: :err :string captures stderr
try "test/call shell-stderr sh -c 'echo error >&2'"
is "$got" "error" "shell captures stderr with :err :string"

# bash-out
try "test/call bash-out echo hello"
is "$got" "hello" "bash-out returns stdout"

# bash-out: runs through bash, so pipes work
try "test/call bash-out 'echo hello | tr h H'"
is "$got" "Hello" "bash-out supports pipes"

done-testing
