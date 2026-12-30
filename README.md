# vesper

Vesper (formerly red-bat) is a native [Blood](https://github.com/anomalyco/blood)
rewrite of [bat](https://github.com/sharkdp/bat), started as a clean-room local
project in the same style as Cruor (the Blood tokei rewrite).

This is the first milestone: a working Blood pretty-printer with line
numbers, decorations, themes and built-in syntax highlighting, with no
Rust/Cargo dependency. It is not yet a complete bat replacement.

## Build

Requires Blood 0.0.26.

```sh
blood check
blood test --release
blood build --release vesper.main -o vesper
./vesper --help
```

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/hakergeniusz/vesper/main/install.sh | sh
```

Downloads the latest release for Linux x86_64/aarch64 or macOS arm64/x86_64,
verifies its SHA-256 checksum, and installs `vesper` to `~/.local/bin`
(override with `BINDIR=/some/dir`; pin a version with `VERSION=0.1.1`).

## Implemented in the first milestone

- Reads files and stdin (`-` or no arguments), multiple-file output, binary
  detection with `-A`/`--binary=as-text` override, `-E/--quiet-empty`.
- Styles: `plain`, `numbers` (`-n`), `number-nonblank` (`-b`), `default`,
  `full`, component lists and additive `+`/`-` style tweaks; grid borders,
  `File:`/`Size:` headers, terminal-width-aware layout (TTY ioctl width,
  `COLUMNS`, `BAT_WIDTH`, and `+N`/`-N` offsets), CJK/Unicode display-width
  wrapping, and `NO_COLOR` handling.
- Line ranges (`-r/--line-range`) including `N`, `N:M`, open, `+N`, `-N:`
  and context forms; highlight ranges (`-H`) with decoration support.
- Tab expansion (`--tabs`, 0 passes tabs through), `-A/--show-all` with
  Unicode/caret non-printable notation, `-S/--chop-long-lines`,
  `--wrap=never|character|word`, `-s/--squeeze-blank`, `--squeeze-limit`,
  `--strip-ansi`, margins and `--diff-context` parsing.
- Syntax highlighting: 21 built-in languages (Blood, Rust, C/C++, Python,
  Bash, JavaScript/TypeScript, JSON, TOML, YAML, Go, Java, XML/HTML, CSS,
  Markdown, SQL, INI, Dockerfile, Makefile, Diff, Plain Text), with line/block
  comments, strings, numbers, keywords, constants, functions and types.
  Markdown headings, list bullets, inline code spans and bold spans use bat's
  theme palette, including spans that cross wrapped pieces.
- Built-in themes: all 27 bat themes (1337, Catppuccin variants, Coldark,
  DarkNeon, Dracula, GitHub, Monokai Extended variants, Nord, OneHalf,
  Solarized, Sublime Snazzy, TwoDark, ansi, base16, gruvbox, zenburn);
  colour palettes are generated from bat's own theme colours in
  `tools/gen_themes.py`. `--list-themes`, `--list-languages`, `--theme` and
  `BAT_THEME`/`BAT_STYLE`/`COLUMNS` environment handling.
- Colors/decorations auto/always/never, `-f/--force-colorization`,
  `-p/--plain` (and `-pp` disabling paging), automatic paging through
  `--pager`/`BAT_PAGER`/`PAGER` or `less -R -F -K --no-init` on a TTY,
  `BAT_PAGING`, `--paging=auto|always|never`, `--map-syntax`,
  `--ignored-suffix`, `--file-name`.

## Differential parity

`tools/parity.sh` compares `vesper` against `/usr/bin/bat` (0.27.0) on a
generated fixture. The current suite passes **40/40** cases: 37 structural
cases with `--color=never` (plain, default/full/custom styles, multiple files,
line ranges, numbering/nonblank numbering, tabs, non-printables
(unicode/caret), Unicode wrapping/chop modes, header wrapping at narrow
widths, binary banners, squeeze-blank, quiet-empty and additive style specs)
plus 3 per-character colour cases comparing active ANSI styles against bat,
including Markdown spans across wrapped lines, the Dracula theme and fenced
Markdown code blocks. Colour
output uses the same 256-colour/ANSI palette as bat for all 27 themes, and the
default Monokai Extended theme matches bat's per-character colours on common
Rust, shell, JSON and Markdown constructs. Exact byte-level SGR segmentation
and complex scope rules still differ because vesper uses its own lightweight
lexer rather than bat's full Sublime grammar database.

## Known gaps (next milestones)

- The built-in `minus` pager is not implemented (`--pager=builtin` falls back
  to the configured/default pager).
- Git diff mode (`-d`) and change markers are accepted but not implemented.
- Syntax assets are an internal lightweight highlighter, not bat's full
  Sublime syntax database; complex grammars, heredocs, and some multi-line
  strings will differ from bat. This includes a bat Markdown grammar quirk
  where a heading after a list item with an unclosed `~` (for example
  `- >~300 ...` in `AGENTS.md`) loses its heading color; vesper keeps the
  valid heading color instead of reproducing that quirk.
- Wrapping of ANSI-colored multi-token lines and highlight-line backgrounds
  are approximate; `--strip-ansi` defaults to never and only strips with
  `--strip-ansi=always`; `--sanitize` is parsed but not applied.
- Config files (`--config-file`), cache generation, shell completions,
  custom assets and cross-platform CI/packaging are next milestones.

## Tests

`tests/bat_tests.blood` covers language detection, themes, highlighting
(including wrapped Markdown spans), line-range parsing, non-printable/tab/ANSI
handling, display-width wrapping, terminal-width offsets, fenced Markdown
blocks, size formatting and style specs. 17/17 unit tests pass with Blood 0.0.26, and all 40 differential
parity cases pass against bat 0.27.0.

## License

MIT (see `LICENSE`). This is an independent Blood implementation; bat
itself is MIT/Apache-2.0 and upstream was used only as a behavioral/CLI
reference.
