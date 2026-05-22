#!/usr/bin/env bash
set -euo pipefail

colors_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
themes_file="$colors_dir/themes.json"
current_theme_file="$colors_dir/current-theme"
generated_dir="$colors_dir/generated"
kitty_colors_file="$generated_dir/kitty/colors.conf"

theme_count="$(
  python3 - "$themes_file" <<'PY'
from pathlib import Path
import json
import sys

themes = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["themes"]
print(len(themes))
PY
)"

if [[ "$theme_count" -eq 0 ]]; then
  echo "No themes found in $themes_file" >&2
  exit 1
fi

current_index="0"
if [[ -s "$current_theme_file" ]]; then
  current_index="$(<"$current_theme_file")"
fi

if ! [[ "$current_index" =~ ^[0-9]+$ ]]; then
  echo "Current theme index must be a number: $current_index" >&2
  exit 1
fi

next_index=$(( (current_index + 1) % theme_count ))
printf '%s\n' "$next_index" > "$current_theme_file"

theme_name="$(
  python3 - "$themes_file" "$next_index" <<'PY'
from pathlib import Path
import json
import sys

themes = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["themes"]
print(themes[int(sys.argv[2])]["name"])
PY
)"

while IFS= read -r -d '' generator; do
  python3 "$generator"
done < <(find "$generated_dir" -mindepth 2 -maxdepth 2 -name generate.py -type f -print0 | sort -z)

runtime_dir="${XDG_RUNTIME_DIR:-/tmp}"
for socket in "$runtime_dir"/kitty-theme-*; do
  [[ -S "$socket" ]] || continue
  kitty @ --to "unix:$socket" set-colors --all --configured "$kitty_colors_file" >/dev/null 2>&1 || true
done

pkill -x hyprlauncher >/dev/null 2>&1 || true

echo "Switched to theme $next_index: $theme_name"
