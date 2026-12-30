#!/usr/bin/env python3
import subprocess, re, os, tempfile, pathlib

RUST_SAMPLE = '''// comment here
/* block comment */
fn function_name(arg: Type) -> Result<Type, Error> {
    let value = 42; // number
    let truth = true;
    let text = "hello";
    some_call(value);
    Some(value)
}
const MAX: usize = 10;
struct Foo { field: u32 }
'''
JSON_SAMPLE = '''{\n  "name": "value",\n  "num": 12\n}\n'''
MD_SAMPLE = '''# Heading\n\nText with `code` and **bold**.\n\n- item\n'''
DIFF_SAMPLE = '''--- a/file
+++ b/file
@@ -1,2 +1,2 @@
-old line
+new line
 context
'''
env = dict(os.environ)
env.pop('NO_COLOR', None)
env['TERM'] = 'xterm-256color'
pat = re.compile(r'\x1b\[([0-9;]*)m')

def segments(text):
    # yields (chunk, active_code) where active_code is the last SGR code before chunk
    pos = 0
    code = ''
    for m in pat.finditer(text):
        chunk = text[pos:m.start()]
        if chunk:
            yield chunk, code
        code = m.group(1)
        pos = m.end()
    if pos < len(text):
        yield text[pos:], code

def find_code(out, target, exact=False):
    for chunk, code in segments(out):
        t = chunk.strip()
        if exact:
            if t == target:
                return normalize(code)
        else:
            if target in t:
                return normalize(code)
    return ''

def normalize(code):
    if code == '0':
        return ''
    return code

BAT = os.environ.get('BAT_BIN', '/usr/bin/bat')

def run_bat(theme, args, path):
    cmd = [BAT, '--color=always', '--paging=never', '--theme=' + theme] + args + [str(path)]
    return subprocess.check_output(cmd, env=env).decode('utf-8', 'replace')

def main():
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='bat-themes-'))
    rs = tmp / 'sample.rs'
    rs.write_text(RUST_SAMPLE)
    df = tmp / 'sample.diff'
    df.write_text(DIFF_SAMPLE)
    js = tmp / 'sample.json'
    js.write_text(JSON_SAMPLE)
    md = tmp / 'sample.md'
    md.write_text(MD_SAMPLE)
    names = subprocess.check_output([BAT, '--list-themes'], env={**env, 'TERM': 'dumb', 'NO_COLOR': '1'}).decode().splitlines()
    names = [n.strip() for n in names if n.strip()]
    for name in names:
        plain = run_bat(name, ['--decorations=never', '--style=plain'], rs)
        fg = find_code(plain, '(', exact=True) or find_code(plain, '{', exact=True)
        comment = find_code(plain, 'comment here', exact=True)
        string = find_code(plain, 'hello', exact=True)
        keyword = find_code(plain, 'fn', exact=True)
        number = find_code(plain, '42', exact=True)
        constant = find_code(plain, 'true', exact=True)
        function = find_code(plain, 'function_name', exact=True)
        call = find_code(plain, 'some_call', exact=True)
        parameter = find_code(plain, 'arg', exact=True)
        operator = find_code(plain, '=', exact=True)
        json_out = run_bat(name, ['--decorations=never', '--style=plain'], js)
        key = find_code(json_out, 'name', exact=True)
        md_out = run_bat(name, ['--decorations=never', '--style=plain'], md)
        heading = find_code(md_out, 'Heading', exact=True)
        markup_code = find_code(md_out, 'code', exact=True)
        markup_bold = find_code(md_out, 'bold', exact=True)
        bullet = find_code(md_out, '-', exact=True)
        type_name = find_code(plain, 'Result', exact=True)
        if not type_name:
            type_name = find_code(plain, 'Foo', exact=True)
        deco = run_bat(name, ['--decorations=always', '--style=default', '--terminal-width=40'], rs)
        line_no = find_code(deco, '1', exact=True)
        grid = find_code(deco, '─')
        header = find_code(deco, 'File:')
        hl = run_bat(name, ['--decorations=never', '--style=plain', '--highlight-line=2'], rs)
        highlight_bg = ''
        for chunk, code in segments(hl):
            if '48;' in code:
                highlight_bg = code
                break
        diff = run_bat(name, ['--decorations=never', '--style=plain', '--language=diff'], df)
        deletion = find_code(diff, 'old line', exact=True)
        addition = find_code(diff, 'new line', exact=True)
        def q(s): return s.replace('\\', '\\\\').replace('"', '\\"')
        print(f'    v.push(Theme {{ key: "{q(name)}", name: "{q(name)}", fg: "{q(fg)}", comment: "{q(comment)}", string: "{q(string)}", keyword: "{q(keyword)}", constant: "{q(constant)}", number: "{q(number)}", function: "{q(function)}", call: "{q(call)}", parameter: "{q(parameter)}", heading: "{q(heading)}", markup_code: "{q(markup_code)}", markup_bold: "{q(markup_bold)}", bullet: "{q(bullet)}", operator: "{q(operator)}", json_key: "{q(key)}", type_name: "{q(type_name)}", line_no: "{q(line_no)}", grid: "{q(grid)}", header: "{q(header)}", addition: "{q(addition)}", deletion: "{q(deletion)}", highlight_bg: "{q(highlight_bg)}", }})')

if __name__ == '__main__':
    main()
