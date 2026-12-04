#!/usr/bin/env bash
# Copy the rook skill from LambdaTest/rook into the Codex plugin and the
# skills-only Claude plugin.
#
#   scripts/sync-codex-skill.sh [REF]          update both copies from REF
#   scripts/sync-codex-skill.sh --check [REF]  exit 1 if either copy differs from REF
#
# REF is a branch, tag or commit of LambdaTest/rook (default: main). The skill's
# canonical copy is skill-installer/skills/ there; codex/rook/skills/rook and
# plugins/rook-skills/skills/rook carry it unchanged, and codex/skill-source.txt
# records the source commit. A destination's own agents/ folder (Codex and
# ChatGPT metadata, agents/openai.yaml) is not part of the skill: the check
# ignores it and an update keeps it.
set -euo pipefail

repo_url="${ROOK_SKILL_REPO:-https://github.com/LambdaTest/rook.git}"
src_path="skill-installer/skills"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dests=(codex/rook/skills/rook plugins/rook-skills/skills/rook)
record="$root/codex/skill-source.txt"

check=0
if [[ "${1:-}" == "--check" ]]; then
  check=1
  shift
fi
ref="${1:-main}"

tmp="$(mktemp -d)"
trap 'rm -r -f -- "$tmp"' EXIT

git -C "$tmp" init -q
git -C "$tmp" remote add origin "$repo_url"
git -C "$tmp" fetch -q --depth 1 --filter=blob:none origin "$ref"
git -C "$tmp" sparse-checkout set --no-cone "/$src_path/"
git -C "$tmp" checkout -q FETCH_HEAD
sha="$(git -C "$tmp" rev-parse HEAD)"

if [[ ! -f "$tmp/$src_path/SKILL.md" ]]; then
  echo "error: $src_path/SKILL.md not found at $ref ($sha)" >&2
  exit 2
fi

if [[ "$check" == 1 ]]; then
  status=0
  for d in "${dests[@]}"; do
    if diff -r -x agents "$tmp/$src_path" "$root/$d" >/dev/null; then
      echo "$d matches LambdaTest/rook $sha"
    else
      echo "$d differs from LambdaTest/rook $sha; run scripts/sync-codex-skill.sh $ref" >&2
      diff -r -x agents "$tmp/$src_path" "$root/$d" >&2 || true
      status=1
    fi
  done
  exit "$status"
fi

for d in "${dests[@]}"; do
  if [[ -d "$root/$d/agents" ]]; then
    mkdir -p "$tmp/keep/$d"
    cp -R "$root/$d/agents" "$tmp/keep/$d/"
  fi
  if [[ -d "$root/$d" ]]; then
    rm -r -- "${root:?}/$d"
  fi
  mkdir -p "$root/$d"
  cp -R "$tmp/$src_path/." "$root/$d/"
  if [[ -d "$tmp/keep/$d/agents" ]]; then
    cp -R "$tmp/keep/$d/agents" "$root/$d/"
  fi
done
printf 'LambdaTest/rook %s %s/\n' "$sha" "$src_path" >"$record"
echo "copied $src_path from LambdaTest/rook $sha to ${dests[*]}"
echo "if the skill changed, raise version in codex/rook/.codex-plugin/plugin.json and plugins/rook-skills/.claude-plugin/plugin.json"
