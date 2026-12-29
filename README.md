# bat_blood

A native [Blood](https://github.com/anomalyco/blood) rewrite of
[bat](https://github.com/sharkdp/bat), started as a clean-room local project in
the same style as Cruor (the Blood tokei rewrite).

This is the first milestone: a working Blood pretty-printer with line
numbers, decorations, themes and built-in syntax highlighting, with no
Rust/Cargo dependency. It is not yet a complete bat replacement.

## Build

Requires Blood 0.0.26.

```sh
blood check
blood test --release
blood build --release bat_blood.main -o bat-blood
./bat-blood --help
```

## Implemented in the first milestone

- Reads files and stdin (`-` or no arguments), multiple-file output, binary
  detection with `-A`/`--binary=as-text` override, `-E/--quiet-empty`.
- Styles: `plain`, `numbers` (`-n`), `number-nonblank` (`-b`), `default`,
  `full`, component lists and additive `+`/`-` style tweaks; grid borders,
  `File:`/`Size:` headers, terminal-width-aware layout.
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
- Built-in themes: Monokai Extended variants, GitHub, OneHalfDark/Light,
  Dracula, Nord, TwoDark and ansi; `--list-themes`, `--list-languages`,
  `--theme` and `BAT_THEME`/`BAT_STYLE`/`COLUMNS` environment handling.
- Colors/decorations auto/always/never, `-f/--force-colorization`,
  `-p/--plain` (and `-pp` paging alias), `--paging`, `--pager` parsing,
  `--map-syntax`, `--ignored-suffix`, `--file-name`.

## Known gaps (next milestones)

- Actual pager spawning (`less`/built-in pager) is not wired yet; output is
  written directly.
- Git diff mode (`-d`) and change markers are accepted but not implemented.
- Syntax assets are an internal lightweight highlighter, not bat's full
  Sublime syntax database; complex grammars, heredocs, and some multi-line
  strings will differ from bat.
- Wrapping of ANSI-colored multi-token lines and highlight-line backgrounds
  are approximate; `--strip-ansi` defaults to never and only strips with
  `--strip-ansi=always`; `--sanitize` is parsed but not applied.
- Config files (`--config-file`), cache generation, shell completions,
  custom assets and cross-platform CI/packaging are next milestones.

## Tests

`tests/bat_tests.blood` covers language detection, themes, highlighting,
line-range parsing, non-printable/tab/ANSI handling, wrapping, size formatting
and style specs. 7/7 tests pass with Blood 0.0.26.

## License

MITNC-1.0 (see `LICENSE`). This is an independent Blood implementation; bat
itself is MIT/Apache-2.0 and upstream was used only as a behavioral/CLI
reference.
