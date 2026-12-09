#!/usr/bin/env bash
# Set up the Orca team harness (Manta / Octo / Hammer / Jelly) on this machine.
#   install.sh            check only: report what is missing or different (default)
#   install.sh --apply    install pstack, write its config, copy bot files into the Orca bot folders
set -euo pipefail

MODE=check
[ "${1:-}" = "--apply" ] && MODE=apply
REPO=$(cd "$(dirname "$0")/.." && pwd -P)
BOTS=${ORCA_BOTS_DIR:-$HOME/.orca/bots}
problems=0
say()  { printf '%s\n' "$*"; }
warn() { printf 'NEED: %s\n' "$*"; problems=$((problems + 1)); }

# 1. Tools
for t in claude codex git python3 rsync; do
  command -v "$t" >/dev/null 2>&1 && say "ok   tool $t" || warn "install $t"
done
[ -d "$BOTS" ] && say "ok   Orca bots folder $BOTS" || warn "install Orca and create the bots (no $BOTS)"

# 2. pstack plugin (Claude Code and Codex)
if claude plugin list 2>/dev/null | grep -q 'pstack@pstack-claude'; then say "ok   pstack for Claude Code"
elif [ $MODE = apply ]; then
  claude plugin marketplace add michael-denyer/pstack-claude && claude plugin install pstack@pstack-claude
else warn "pstack for Claude Code (run with --apply)"; fi
if grep -q 'pstack@pstack-claude' "$HOME/.codex/config.toml" 2>/dev/null; then say "ok   pstack for Codex"
elif [ $MODE = apply ]; then
  codex plugin marketplace add michael-denyer/pstack-claude && codex plugin add pstack@pstack-claude
else warn "pstack for Codex (run with --apply)"; fi

# 3. pstack routing hook off (same file for both agents)
for d in "$HOME/.claude" "$HOME/.codex"; do
  f="$d/pstack-models.md"
  if cmp -s "$REPO/setup/config/pstack-models.md" "$f"; then say "ok   $f"
  elif [ $MODE = apply ]; then
    mkdir -p "$d"; [ -f "$f" ] && cp "$f" "$f.bak.$(date +%Y%m%d%H%M%S)"
    cp "$REPO/setup/config/pstack-models.md" "$f"; say "set  $f"
  else warn "$f differs from setup/config/pstack-models.md"; fi
done

# 4. Bot folders: find each bot's Orca home by the name in its bot.json, then copy tracked files
home_of() {
  for j in "$BOTS"/*/bot.json; do
    [ -f "$j" ] || continue
    python3 -c 'import json,sys; sys.exit(0 if json.load(open(sys.argv[1])).get("name")==sys.argv[2] else 1)' "$j" "$1" \
      && { dirname "$j"; return 0; }
  done
  return 1
}
while IFS=$'\t' read -r folder name agent; do
  case "$folder" in ''|'#'*) continue ;; esac
  if ! home=$(home_of "$name"); then
    warn "create the bot \"$name\" (agent: $agent) in Orca, then run this again"; continue
  fi
  home=$(cd "$home" && pwd -P)
  src="$REPO/$folder"
  if [ "$home" = "$src" ]; then say "ok   $name (repo is the bot folder)"; continue; fi
  for rel in SOUL.md .claude/settings.json; do
    [ -f "$src/$rel" ] || continue
    if cmp -s "$src/$rel" "$home/$rel"; then continue
    elif [ $MODE = apply ]; then
      mkdir -p "$(dirname "$home/$rel")"; [ -f "$home/$rel" ] && cp "$home/$rel" "$home/$rel.bak.$(date +%Y%m%d%H%M%S)"
      cp "$src/$rel" "$home/$rel"; say "set  $home/$rel"
    else warn "$home/$rel differs"; fi
  done
  for s in "$src"/skills/*/; do
    [ -d "$s" ] || continue
    dst="$home/skills/$(basename "$s")/"
    if diff -rq "$s" "$dst" >/dev/null 2>&1; then continue
    elif [ $MODE = apply ]; then mkdir -p "$dst"; rsync -a --delete "$s" "$dst"; say "set  $dst"
    else warn "$dst differs"; fi
  done
  say "ok   $name -> $home"
done < "$REPO/setup/bots.tsv"

# 5. Publishing check: tracked files must not hold home paths, emails or private words
if git -C "$REPO" rev-parse >/dev/null 2>&1; then
  pat='/Users/[a-z]|/home/[a-z]|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}'
  [ -f "$REPO/setup/private-words.local" ] && pat="$pat|$(grep -v '^#' "$REPO/setup/private-words.local" | grep . | paste -sd'|' -)"
  hits=$(cd "$REPO" && git ls-files -z | xargs -0 grep -n -i -E "$pat" -- 2>/dev/null | grep -v '^setup/install.sh:' || true)
  if [ -n "$hits" ]; then printf '%s\n' "$hits"; warn "remove the private text above before publishing"; else say "ok   no private text in tracked files"; fi
fi

say ""; [ $problems -eq 0 ] && say "All set." || say "$problems item(s) need attention."
