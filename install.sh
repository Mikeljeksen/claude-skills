#!/usr/bin/env bash
# Install Claude Code skills, mods and plugins listed in skills.txt and plugins.txt.
#
#   ./install.sh                    everything (skills, mods, plugins); also updates what is installed
#   ./install.sh <name> <name> ...  only these (skill, mod and plugin names all work)
#   ./install.sh --skills-only      skills only
#   ./install.sh --plugins-only     mods and plugins only
#   ./install.sh --update           update only what is already installed; installs nothing new
#   ./install.sh --list             show everything installable
#
# Skills go to ~/.claude/skills (or $CLAUDE_SKILLS_DIR), fetched fresh from their original repo.
# HyperFrames skills are installed with their own CLI (npx hyperframes), falling back to git.
# Mods and plugins are installed with `claude plugin`.
# Needs git 2.25+. On Windows run it from Git Bash, not PowerShell.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_TXT="$HERE/skills.txt"
PLUGINS_TXT="$HERE/plugins.txt"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
HF_REPO="heygen-com/hyperframes"

rows()   { awk '!/^[[:space:]]*(#|$)/' "$1"; }
field()  { rows "$1" | awk -v n="$2" -v f="$3" '$1==n {print $f; exit}'; }
claude_bin() {
  command -v claude 2>/dev/null && return
  ls -t "$HOME/Library/Application Support/Claude/claude-code"/*/*/claude.app/Contents/MacOS/claude 2>/dev/null | head -1
}

WANT_SKILLS=1; WANT_PLUGINS=1; UPDATE_ONLY=0; args=()
for a in "$@"; do
  case "$a" in
    --skills-only)  WANT_PLUGINS=0 ;;
    --plugins-only) WANT_SKILLS=0 ;;
    --update)       UPDATE_ONLY=1 ;;
    --list)
      echo "Skills (skills.txt):"
      rows "$SKILLS_TXT" | while read -r n r p; do printf '  %-34s https://github.com/%s/tree/HEAD/%s\n' "$n" "$r" "$p"; done
      echo "Mods and plugins (plugins.txt):"
      rows "$PLUGINS_TXT" | while read -r n r m k; do printf '  %-34s %-7s https://github.com/%s\n' "$n" "$k" "$r"; done
      exit 0 ;;
    -h|--help) sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown flag: $a (see --help)" >&2; exit 1 ;;
    *)  args+=("$a") ;;
  esac
done

skills=(); plugins=()
if [[ ${#args[@]} -gt 0 ]]; then
  for n in "${args[@]}"; do
    if   [[ -n "$(field "$SKILLS_TXT" "$n" 2)" ]];  then skills+=("$n")
    elif [[ -n "$(field "$PLUGINS_TXT" "$n" 2)" ]]; then plugins+=("$n")
    else echo "  ?  $n is not in skills.txt or plugins.txt, skipping" >&2; fi
  done
else
  [[ $WANT_SKILLS -eq 1 ]]  && while read -r n _; do skills+=("$n");  done < <(rows "$SKILLS_TXT")
  [[ $WANT_PLUGINS -eq 1 ]] && while read -r n _; do plugins+=("$n"); done < <(rows "$PLUGINS_TXT")
fi

CLAUDE=""
if [[ ${#plugins[@]} -gt 0 || $UPDATE_ONLY -eq 1 ]]; then CLAUDE="$(claude_bin || true)"; fi

if [[ $UPDATE_ONLY -eq 1 ]]; then
  keep=(); for n in "${skills[@]+"${skills[@]}"}"; do [[ -e "$DEST/$n" ]] && keep+=("$n"); done
  skills=("${keep[@]+"${keep[@]}"}")
  have="$([[ -n "$CLAUDE" ]] && "$CLAUDE" plugin list 2>/dev/null || true)"
  keep=(); for n in "${plugins[@]+"${plugins[@]}"}"; do grep -q "$n@" <<<"$have" && keep+=("$n"); done
  plugins=("${keep[@]+"${keep[@]}"}")
fi

mkdir -p "$DEST"
done_skills=0; done_plugins=0; skipped=0

# HyperFrames skills: their own CLI installs and updates them.
hf=(); rest=()
for n in "${skills[@]+"${skills[@]}"}"; do
  if [[ "$(field "$SKILLS_TXT" "$n" 2)" == "$HF_REPO" ]]; then hf+=("$n"); else rest+=("$n"); fi
done
if [[ ${#hf[@]} -gt 0 && -z "${CLAUDE_SKILLS_DIR:-}" ]] && command -v npx >/dev/null 2>&1; then
  echo "  ↓  HyperFrames skills via npx hyperframes skills update"
  if npx -y hyperframes@latest skills update "${hf[@]}"; then
    done_skills=$((done_skills + ${#hf[@]})); skills=("${rest[@]+"${rest[@]}"}")
  else
    echo "  !  hyperframes CLI failed, falling back to git" >&2
  fi
fi

# Other skills: one shallow, sparse clone per repo, only the folders we need.
if [[ ${#skills[@]} -gt 0 ]]; then
  CACHE="$(mktemp -d)"; trap 'rm -rf "$CACHE"' EXIT
  for repo in $(for n in "${skills[@]}"; do field "$SKILLS_TXT" "$n" 2; done | sort -u); do
    paths=(); for n in "${skills[@]}"; do [[ "$(field "$SKILLS_TXT" "$n" 2)" == "$repo" ]] && paths+=("$(field "$SKILLS_TXT" "$n" 3)"); done
    dir="$CACHE/${repo//\//_}"
    echo "  ↓  fetching $repo"
    git -c core.longpaths=true clone -q --depth 1 --filter=blob:none --no-checkout "https://github.com/$repo.git" "$dir" \
      && git -C "$dir" config core.longpaths true \
      && git -C "$dir" sparse-checkout set "${paths[@]}" \
      && git -C "$dir" checkout -q \
      || echo "  !  could not fetch $repo (network? git 2.25+?)" >&2
  done
  for n in "${skills[@]}"; do
    repo="$(field "$SKILLS_TXT" "$n" 2)"; from="$CACHE/${repo//\//_}/$(field "$SKILLS_TXT" "$n" 3)"
    if [[ ! -d "$from" ]]; then echo "  !  $n not found in $repo (moved upstream?), skipping" >&2; skipped=$((skipped + 1)); continue; fi
    rm -rf "${DEST:?}/$n"; cp -R "$from" "$DEST/$n"; rm -rf "$DEST/$n/.git"
    echo "  +  $n"; done_skills=$((done_skills + 1))
    if [[ "$n" == "playwright-cli" ]]; then
      if command -v npm >/dev/null 2>&1; then
        echo "  ↓  npm install -g @playwright/cli@latest"
        npm install -g @playwright/cli@latest >/dev/null 2>&1 || echo "  !  could not install @playwright/cli (needs Node 18+)" >&2
      else
        echo "  !  npm not found; playwright-cli also needs: npm install -g @playwright/cli@latest" >&2
      fi
    fi
  done
fi

# Mods and plugins.
if [[ ${#plugins[@]} -gt 0 ]]; then
  if [[ -z "$CLAUDE" ]]; then
    echo "  !  claude CLI not found, skipping: ${plugins[*]}" >&2; skipped=$((skipped + ${#plugins[@]}))
  else
    for p in "${plugins[@]}"; do
      repo="$(field "$PLUGINS_TXT" "$p" 2)"; mp="$(field "$PLUGINS_TXT" "$p" 3)"; kind="$(field "$PLUGINS_TXT" "$p" 4)"
      "$CLAUDE" plugin marketplace add "$repo" >/dev/null 2>&1 || true
      "$CLAUDE" plugin marketplace update "$mp" >/dev/null 2>&1 || true
      if "$CLAUDE" plugin install "$p@$mp" >/dev/null 2>&1 && "$CLAUDE" plugin update "$p@$mp" >/dev/null 2>&1; then
        echo "  +  $p ($kind)"; done_plugins=$((done_plugins + 1))
      else
        echo "  !  $p failed; try: claude plugin marketplace add $repo && claude plugin install $p@$mp" >&2
        skipped=$((skipped + 1))
      fi
    done
  fi
fi

echo
echo "$done_skills skill(s) into $DEST, $done_plugins mod(s)/plugin(s), $skipped skipped"
echo "Open a new Claude Code chat to load them (/clear is not enough)."
