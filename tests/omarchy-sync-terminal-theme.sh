#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

mkdir -p "$tmpdir/tmux"

cat >"$tmpdir/colors.toml" <<'COLORS'
accent = "#112233"
cursor = "#445566"
foreground = "#ddeeff"
background = "#010203"
selection_foreground = "#010203"
selection_background = "#445566"

color0 = "#101010"
color1 = "#aa0000"
color2 = "#00aa00"
color3 = "#aaaa00"
color4 = "#0000aa"
color5 = "#aa00aa"
color6 = "#00aaaa"
color7 = "#aaaaaa"
color8 = "#555555"
color9 = "#ff0000"
color10 = "#00ff00"
color11 = "#ffff00"
color12 = "#0000ff"
color13 = "#ff00ff"
color14 = "#00ffff"
color15 = "#ffffff"
COLORS

cat >"$tmpdir/starship.toml" <<'STARSHIP'
format = """
$directory\
$character"""
palette = 'catppuccin_mocha'

[palettes.catppuccin_mocha]
base = "#1e1e2e"
green = "#a6e3a1"
STARSHIP

OMARCHY_COLORS_FILE="$tmpdir/colors.toml" \
STARSHIP_BASE_CONFIG="$tmpdir/starship.toml" \
STARSHIP_OMARCHY_CONFIG="$tmpdir/starship.omarchy.toml" \
TMUX_OMARCHY_COLORS="$tmpdir/tmux/omarchy-colors.conf" \
  "$repo_root/omarchy/.config/omarchy/bin/sync-terminal-theme"

grep -Fq "palette = 'omarchy'" "$tmpdir/starship.omarchy.toml"
palette_count="$(grep -Fc "palette = 'omarchy'" "$tmpdir/starship.omarchy.toml")"
if [ "$palette_count" -ne 1 ]; then
  echo "expected exactly one Starship palette assignment, found $palette_count" >&2
  exit 1
fi
grep -Fq 'base = "#010203"' "$tmpdir/starship.omarchy.toml"
grep -Fq 'text = "#ddeeff"' "$tmpdir/starship.omarchy.toml"
grep -Fq 'green = "#00aa00"' "$tmpdir/starship.omarchy.toml"
grep -Fq 'set -gq @thm_base "#010203"' "$tmpdir/tmux/omarchy-colors.conf"
grep -Fq 'set -gq @thm_green "#00aa00"' "$tmpdir/tmux/omarchy-colors.conf"
