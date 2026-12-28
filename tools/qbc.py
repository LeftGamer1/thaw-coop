"""Compile a .q file (the syntax qbdump.py prints) to THAW's .qb. Usage: qbc.py <in.q> <out.qb> [qb name]
Scripts and int / float / string / name globals. Scripts are stored uncompressed (the game takes both)."""
import re, struct, sys, zlib

def crc(s):
    if s.startswith('#') and len(s) == 9: return int(s[1:], 16)
    return (zlib.crc32(s.lower().replace('/', '\\').encode()) ^ 0xFFFFFFFF) & 0xFFFFFFFF

NUM = r'-?\d+(?:\.\d+)?'
TOK = re.compile(r'''\s*(?:(//[^\n]*)|("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')|(\(\s*''' + NUM + r'(?:\s*,\s*' + NUM + r'){1,2}\s*\))|(<\.\.\.>)|(<[#A-Za-z_]\w*>)|(#[0-9a-f]{8}|[A-Za-z_]\w*)|(' +
                 r'\d+\.\d+|\d+)|(\|\||&&|<=|>=|[{}\[\]()=.,+\-*/<>:]))')
OPS = {'{': 3, '}': 4, '[': 5, ']': 6, '=': 7, '.': 8, ',': 9, '-': 0xA, '+': 0xB, '/': 0xC, '*': 0xD, '(': 0xE, ')': 0xF,
       '<': 0x12, '<=': 0x13, '>': 0x14, '>=': 0x15, '||': 0x32, '&&': 0x33, ':': 0x42}
KEYS = {'begin': 0x20, 'repeat': 0x21, 'break': 0x22, 'return': 0x29, 'NOT': 0x39}

def tokens(line, where):
    p, out = 0, []
    line = line.rstrip()
    while p < len(line):
        m = TOK.match(line, p)
        if not m: raise SystemExit(f'{where}: cannot read {line[p:p + 30]!r}')
        p = m.end()
        if m.group(1): break
        out.append((m.lastindex, m.group(m.lastindex)))
    return out

def value_end(prev):  # whether a '-' after this token is a subtraction
    return prev and (prev[0] in (3, 5, 6, 7) or prev[1] in (')', ']'))

def compile_script(lines):
    b, stack, prev = bytearray(), [], None
    u16 = lambda at, v: struct.pack_into('<H', b, at, v)
    for where, line in lines:
        b.append(1); prev = None
        toks = tokens(line, where); k = 0
        while k < len(toks):
            kind, t = toks[k]; k += 1
            if kind == 2:
                s = re.sub(r'\\(.)', r'\1', t[1:-1]).encode('latin1') + b'\0'; b += b'\x1b' + struct.pack('<I', len(s)) + s
            elif kind == 3:
                v = [float(x) for x in t[1:-1].split(',')]; b += bytes([0x1F if len(v) == 2 else 0x1E]) + struct.pack('<%df' % len(v), *v)
            elif kind == 4: b.append(0x2C)
            elif kind == 5: b += b'\x2d\x16' + struct.pack('<I', crc(t[1:-1]))
            elif kind == 6:
                if t == 'if': b.append(0x47); stack.append((len(b), where)); b += b'\0\0'
                elif t == 'else':
                    at, _ = stack.pop(); b.append(0x48); stack.append((len(b), where)); b += b'\0\0'; u16(at, len(b) - at)
                elif t == 'endif':
                    if not stack: raise SystemExit(f'{where}: endif without if')
                    at, _ = stack.pop(); b.append(0x28); u16(at, len(b) - at)
                elif t in ('elseif', 'switch', 'case'): raise SystemExit(f'{where}: {t} is not supported')
                elif t in KEYS: b.append(KEYS[t])
                else: b += b'\x16' + struct.pack('<I', crc(t))
            elif kind == 7 or (t == '-' and not value_end(prev) and k < len(toks) and toks[k][0] == 7):
                if t == '-': t = '-' + toks[k][1]; k += 1
                b += (b'\x1a' + struct.pack('<f', float(t))) if '.' in t else (b'\x17' + struct.pack('<i', int(t)))
            else: b.append(OPS[t])
            prev = (kind, t)
    if stack: raise SystemExit(f'{stack[-1][1]}: if without endif')
    return bytes(b) + b'\x01\x24'

def compile_qb(text, name):
    out, fcrc = bytearray(28), crc(name)
    def section(kind, key, val): out.extend(struct.pack('<5I', 0x0400 | kind << 16, crc(key), fcrc, val, 0))
    lines, i = text.split('\n'), 0
    while i < len(lines):
        l = lines[i].strip(); where = f'{name}:{i + 1}'; i += 1
        if not l or l.startswith('//'): continue
        m = re.fullmatch(r'script\s+(#?\w+)', l)
        if m:
            body = []
            while lines[i].strip() != 'endscript': body.append((f'{name}:{i + 1}', lines[i])); i += 1
            i += 1
            code = compile_script([x for x in body if x[1].strip() and not x[1].strip().startswith('//')])
            section(7, m[1], len(out) + 20)
            out += struct.pack('<3I', zlib.crc32(code) & 0xFFFFFFFF, len(code), len(code)) + code
            out += b'\0' * (-len(out) & 3); continue
        m = re.fullmatch(r'(\w+)\s*=\s*(.+)', l)
        if not m: raise SystemExit(f'{where}: expected a script or a global')
        k, t = tokens(m[2], where)[0]
        neg = t == '-'
        if neg: t = '-' + tokens(m[2], where)[1][1]
        if k == 2:
            section(3, m[1], len(out) + 20); s = t[1:-1].encode('latin1') + b'\0'; out += s + b'\0' * (-len(s) & 3)
        elif k == 6: section(0xD, m[1], crc(t))
        elif '.' in t: section(2, m[1], struct.unpack('<I', struct.pack('<f', float(t)))[0])
        else: section(1, m[1], int(t) & 0xFFFFFFFF)
    out[0:28] = struct.pack('<II', 0, len(out)) + bytes.fromhex('1c0802041004080c0c0802041402040c10100c00')
    return bytes(out)

if __name__ == '__main__':
    name = sys.argv[3] if len(sys.argv) > 3 else 'scripts\\coop\\coop.qb'
    open(sys.argv[2], 'wb').write(compile_qb(open(sys.argv[1]).read(), name))
