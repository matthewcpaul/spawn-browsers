#!/bin/zsh
# Copies multi.sh and kill-chrome-profiles.sh into ~/scripts and adds the
# `multi` and `killprofiles` aliases to ~/.zshrc. Safe to run more than once.
set -e

SRC="${0:A:h}"
DEST="$HOME/scripts"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

mkdir -p "$DEST"
cp "$SRC/multi.sh" "$SRC/kill-chrome-profiles.sh" "$DEST/"
chmod +x "$DEST/multi.sh" "$DEST/kill-chrome-profiles.sh"
print "installed scripts in $DEST"

touch "$ZSHRC"
typeset -a missing
grep -q '^alias multi=' "$ZSHRC" || missing+=("alias multi='~/scripts/multi.sh'")
grep -q '^alias killprofiles=' "$ZSHRC" || missing+=("alias killprofiles='~/scripts/kill-chrome-profiles.sh'")

if (( ${#missing} )); then
  {
    print
    print '# multi chrome profile helpers'
    print -l -- $missing
  } >> "$ZSHRC"
  print "added ${#missing} alias(es) to $ZSHRC"
else
  print "aliases already in $ZSHRC"
fi

print 'open a new terminal, or run: source ~/.zshrc'
