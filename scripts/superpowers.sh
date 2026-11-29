#!/usr/bin/env bash
# Maintains vendor/superpowers: a pinned copy of obra/superpowers (skills/ and LICENSE) with
# the skill prefix renamed from `superpowers:` to `loom-kit:`.
#   scripts/superpowers.sh sync   replace vendor/superpowers with a fresh copy of the pinned tag
#   scripts/superpowers.sh check  fail (exit 1) if vendor/superpowers differs from that copy
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mode="${1:-}"
[[ "$mode" == sync || "$mode" == check ]] || { echo "usage: $0 sync|check" >&2; exit 2; }

# kit.toml is flat: read `key = "value"` by line match.
toml() { sed -n "s/^$1[[:space:]]*=[[:space:]]*\"\(.*\)\"[[:space:]]*\$/\1/p" "$root/kit.toml" | head -n1; }
tag="$(toml superpowers)"
repo="$(toml superpowers_repo)"
[[ -n "$tag" && -n "$repo" ]] || { echo "kit.toml: superpowers or superpowers_repo missing" >&2; exit 2; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git -c core.autocrlf=false -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" "$repo" "$tmp/src"
mkdir -p "$tmp/target"
cp -R "$tmp/src/skills" "$tmp/target/skills"
cp "$tmp/src/LICENSE" "$tmp/target/LICENSE"

# D2: rename the skill prefix, in markdown files only. `-i.bak` works on GNU and BSD sed.
find "$tmp/target/skills" -type f -name '*.md' -exec sed -i.bak 's/superpowers:/loom-kit:/g' {} +
find "$tmp/target/skills" -type f -name '*.bak' -delete

# Spec §8: a copied skill must not share a folder name with one of the kit's own skills.
for dir in "$tmp"/target/skills/*/; do
  name="$(basename "$dir")"
  for own in "$root"/skills/*/"$name"; do
    if [[ -d "$own" ]]; then
      echo "name clash: superpowers skill '$name' also exists at ${own#"$root"/}" >&2
      exit 1
    fi
  done
done

if [[ "$mode" == sync ]]; then
  rm -rf "$root/vendor/superpowers"
  mkdir -p "$root/vendor"
  cp -R "$tmp/target" "$root/vendor/superpowers"
  echo "vendor/superpowers synced to $tag"
else
  if diff -r "$tmp/target" "$root/vendor/superpowers"; then
    echo "vendor/superpowers matches $tag"
  else
    echo "vendor/superpowers differs from $tag; run scripts/superpowers.sh sync" >&2
    exit 1
  fi
fi
