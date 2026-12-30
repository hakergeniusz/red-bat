#!/usr/bin/env python3
"""Compare terminal output character-by-character including active ANSI styles."""
import re
import sys

OSC = re.compile(r"\x1b\][^\x07]*(?:\x07|\x1b\\)")
SGR = re.compile(r"\x1b\[([0-9;]*)m")
OTHER_ESC = re.compile(r"\x1b\[[0-9;?]*[A-DF-LN-Za-ln-z]")


def styled_lines(path):
    text = open(path, encoding="utf-8", errors="replace").read()
    text = OSC.sub("", text)
    text = OTHER_ESC.sub("", text)
    code = ""
    lines = [[]]
    pos = 0
    for m in SGR.finditer(text):
        chunk = text[pos:m.start()]
        for ch in chunk:
            if ch == "\n":
                lines.append([])
            else:
                lines[-1].append((ch, code))
        code = m.group(1)
        pos = m.end()
    for ch in text[pos:]:
        if ch == "\n":
            lines.append([])
        else:
            lines[-1].append((ch, code))
    norm = lambda c: "" if c in ("", "0") else c
    return [[(ch, norm(code)) for ch, code in line] for line in lines]


def main():
    if len(sys.argv) != 3:
        print("usage: color_parity.py BAT_OUTPUT RED_BAT_OUTPUT", file=sys.stderr)
        return 2
    left = styled_lines(sys.argv[1])
    right = styled_lines(sys.argv[2])
    if len(left) != len(right):
        print(f"line count differs: bat={len(left)} red-bat={len(right)}")
        return 1
    for line_no, (a, b) in enumerate(zip(left, right), 1):
        if a == b:
            continue
        text_a = "".join(ch for ch, _ in a)
        text_b = "".join(ch for ch, _ in b)
        if text_a != text_b:
            print(f"line {line_no} text differs:\n  bat: {text_a!r}\n  red: {text_b!r}")
            return 1
        for col, ((ch, ca), (_, cb)) in enumerate(zip(a, b), 1):
            if ca != cb:
                print(f"line {line_no} col {col} {ch!r}: bat={ca!r} red-bat={cb!r}")
                return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
