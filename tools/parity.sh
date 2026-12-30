#!/usr/bin/env bash
ROOT=$(cd "$(dirname "$0")/.." && pwd)
FIX=$(mktemp -d /tmp/red-bat-parity.XXXXXX)
trap 'rm -rf "$FIX"' EXIT
BAT=/usr/bin/bat
RB="$ROOT/red-bat"

mkdir -p "$FIX"
printf 'fn main() {\n    println!("hi");\n}\n' > "$FIX/demo.rs"
printf '#!/bin/sh\necho hi\n' > "$FIX/run.sh"
printf 'one\n\n\n\nfive\nsix\n' > "$FIX/blanks.txt"
printf 'alpha\tbeta\nx\x00y\n' > "$FIX/ctrl.txt"
: > "$FIX/empty.txt"
printf 'a\tb\n123456789012345678901234567890\n' > "$FIX/tabs.txt"
printf '\x00\x01binary' > "$FIX/bin.dat"
printf 'hello\nworld\n' > "$FIX/a.txt"

run_color_case() {
  name="$1"; shift
  "$BAT" --color=always "$@" > "$FIX/bat-$name" 2>&1
  "$RB" --color=always "$@" > "$FIX/rb-$name" 2>&1
  if python3 "$ROOT/tools/color_parity.py" "$FIX/bat-$name" "$FIX/rb-$name"; then
    echo "PASS $name"
  else
    echo "FAIL $name"
  fi
}

run_case() {
  name="$1"; shift
  eout=$("$BAT" "$@" 2>&1); eec=$?
  bout=$("$RB" "$@" 2>&1); bec=$?
  if [ "$eout" == "$bout" ] && [ "$eec" == "$bec" ]; then
    echo "PASS $name"
  else
    echo "FAIL $name (bat=$eec red-bat=$bec)"
    diff -u <(printf '%s\n' "$eout") <(printf '%s\n' "$bout") | head -25
  fi
}
run_case plain --color=never --style=plain --paging=never "$FIX/demo.rs"
run_case plain_deco --decorations=never --color=never --style=plain --paging=never "$FIX/demo.rs"
run_case default_pipe "$FIX/demo.rs"
run_case numbers --decorations=always --color=never --style=numbers --paging=never "$FIX/demo.rs"
run_case default --decorations=always --color=never --style=default --paging=never "$FIX/demo.rs"
run_case full --decorations=always --color=never --style=full --paging=never "$FIX/demo.rs"
run_case custom --decorations=always --color=never --style=numbers,header-filename,grid --paging=never "$FIX/demo.rs"
run_case multi --decorations=always --color=never --style=default --paging=never "$FIX/a.txt" "$FIX/demo.rs"
run_case range1 --decorations=always --color=never --style=numbers --paging=never -r 2:4 "$FIX/blanks.txt"
run_case range2 --decorations=always --color=never --style=numbers --paging=never -r 5: "$FIX/blanks.txt"
run_case range3 --decorations=always --color=never --style=numbers --paging=never -r -2: "$FIX/blanks.txt"
run_case range4 --decorations=always --color=never --style=numbers --paging=never -r 2:+2 "$FIX/blanks.txt"
run_case showall --decorations=never --color=never --style=plain --paging=never -A "$FIX/ctrl.txt"
run_case number_flag --decorations=always --color=never --paging=never -n "$FIX/blanks.txt"
run_case nonblank --decorations=always --color=never --paging=never -b "$FIX/blanks.txt"
run_case p_flag --decorations=always --color=never --paging=never -p "$FIX/demo.rs"
run_case tabs2 --decorations=always --color=never --style=numbers --paging=never --tabs=2 "$FIX/tabs.txt"
run_case wrap_never --decorations=never --color=never --style=plain --paging=never --wrap=never --terminal-width=20 "$FIX/tabs.txt"
run_case chop --decorations=never --color=never --style=plain --paging=never -S --terminal-width=20 "$FIX/tabs.txt"
run_case wrap_char --decorations=never --color=never --style=plain --paging=never --wrap=character --terminal-width=10 "$FIX/tabs.txt"
run_case wrap_word --decorations=never --color=never --style=plain --paging=never --wrap=word --terminal-width=10 "$FIX/tabs.txt"
run_case quiet_empty --decorations=never --color=never --style=plain --paging=never -E "$FIX/empty.txt"
run_case binary --decorations=always --color=never --style=default --paging=never "$FIX/bin.dat"
run_case squeeze --decorations=never --color=never --style=plain --paging=never -s "$FIX/blanks.txt"
run_case squeeze_limit --decorations=never --color=never --style=plain --paging=never --squeeze-limit=2 "$FIX/blanks.txt"
run_case plain_tabs --color=never --style=plain --paging=never "$FIX/tabs.txt"
run_case tabs0 --decorations=always --color=never --style=numbers --paging=never --tabs=0 "$FIX/tabs.txt"
run_case char_wrap_numbers --decorations=always --color=never --style=numbers --paging=never --wrap=character --terminal-width=10 "$FIX/tabs.txt"
run_case char_wrap_grid --decorations=always --color=never --style=default --paging=never --wrap=character --terminal-width=20 "$FIX/demo.rs"
run_case auto_wrap_grid --decorations=always --color=never --style=default --paging=never --terminal-width=20 "$FIX/demo.rs"
run_case narrow_header --decorations=always --color=never --style=default --paging=never --terminal-width=20 "$FIX/tabs.txt"
run_case squeeze_with_limit --decorations=never --color=never --style=plain --paging=never -s --squeeze-limit=2 "$FIX/blanks.txt"
run_case binary_full --decorations=always --color=never --style=full --paging=never "$FIX/bin.dat"
run_case showall_caret --decorations=never --color=never --style=plain --paging=never -A --nonprintable-notation=caret "$FIX/ctrl.txt"
run_case style_tweak --decorations=always --color=never --style=+header-filesize,-changes --paging=never "$FIX/demo.rs"
printf '# Heading\n\n- item with `code` and **bold** text\n\nA long paragraph with `inline code that spans a wrap boundary because it is long` and **bold words that also span a wrap boundary** plus an em dash — and arrow →.\n' > "$FIX/unicode.md"
printf 'reversible step — ask; never commit or log them.\nA path → file; iterate by editing and never retype inline.\n' > "$FIX/unicode.txt"
run_case unicode_wrap --decorations=always --color=never --style=default --paging=never --terminal-width=80 "$FIX/unicode.txt"
run_case unicode_wrap_word --decorations=always --color=never --style=default --paging=never --wrap=word --terminal-width=40 "$FIX/unicode.txt"
run_color_case color_md_default --decorations=always --style=numbers --paging=never --terminal-width=60 "$FIX/unicode.md"
run_color_case color_md_dracula --theme=Dracula --decorations=always --style=numbers --paging=never --terminal-width=40 "$FIX/unicode.md"
printf '# Fence\n\n```rust\nfn main() { let x = 1; }\n```\n' > "$FIX/fence.md"
run_color_case color_md_fence --decorations=always --style=numbers --paging=never --terminal-width=40 "$FIX/fence.md"
