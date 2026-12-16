#!/bin/zsh
# Copies spawn.sh and kill-chrome-profiles.sh into ~/scripts and adds the
# `spawn` and `killprofiles` aliases to ~/.zshrc. Safe to run more than once.
set -e

SRC="${0:A:h}"
DEST="$HOME/scripts"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

mkdir -p "$DEST"
cp "$SRC/spawn.sh" "$SRC/kill-chrome-profiles.sh" "$DEST/"
chmod +x "$DEST/spawn.sh" "$DEST/kill-chrome-profiles.sh"
print "installed scripts in $DEST"

touch "$ZSHRC"
typeset -a missing
grep -q '^alias spawn=' "$ZSHRC" || missing+=("alias spawn='~/scripts/spawn.sh'")
grep -q '^alias killprofiles=' "$ZSHRC" || missing+=("alias killprofiles='~/scripts/kill-chrome-profiles.sh'")

if (( ${#missing} )); then
  {
    print
    print '# spawn chrome profile helpers'
    print -l -- $missing
  } >> "$ZSHRC"
  print "added ${#missing} alias(es) to $ZSHRC"
else
  print "aliases already in $ZSHRC"
fi

print 'open a new terminal, or run: source ~/.zshrc'
