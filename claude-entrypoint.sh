#!/bin/sh
set -eu

# /home/claude is an empty tmpfs on every start; seed the state file that skips onboarding.
install -m 0600 /etc/claude/claude-state.json "$HOME/.claude.json"

exec claude "$@"
