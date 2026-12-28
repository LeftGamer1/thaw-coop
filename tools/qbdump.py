"""Decompile THAW (PC) .qb.wpc files to readable text. Usage: qbdump.py <names.tsv> <in dir> <out dir>"""
import os, struct, sys

NAMES = {}
nm = lambda c: NAMES.get(c, '#%08x' % c)

def lzss(src, size):
    ring, r, out, i, flags = bytearray(b' ' * 4096), 4078, bytearray(), 0, 0
    while len(out) < size and i < len(src):
        flags >>= 1
        if not flags & 0x100: flags = src[i] | 0xFF00; i += 1
        if flags & 1:
            c = src[i]; i += 1; out.append(c); ring[r] = c; r = (r + 1) & 4095
        else:
            if i + 1 >= len(src): break
            a, b = src[i], src[i + 1]; i += 2
            pos, n = a | ((b & 0xF0) << 4), (b & 15) + 3
            for k in range(n):
                c = ring[(pos + k) & 4095]; out.append(c); ring[r] = c; r = (r + 1) & 4095
    return bytes(out[:size])

class Data:
    """Struct/array data; pointers are relative to the start of `d`."""
    def __init__(s, d): s.d = d
    def u(s, p): return struct.unpack_from('<I', s.d, p)[0]
    def f(s, p): return '%g' % struct.unpack_from('<f', s.d, p)[0]
    def text(s, p, wide=False):
        if wide:
            e = p
            while s.d[e:e + 2] not in (b'\0\0', b''): e += 2
            return repr(s.d[p:e].decode('utf-16-le', 'replace'))
        return repr(s.d[p:s.d.index(b'\0', p)].decode('latin1'))
    def value(s, t, v, ind):
        """t: base type; v: the inline value (or pointer)."""
        if t == 1: return str(v - (1 << 32) if v >> 31 else v)
        if t == 2: return '%g' % struct.unpack('<f', struct.pack('<I', v))[0]
        if t in (3, 0x1C): return s.text(v)
        if t == 4: return s.text(v, True)
        if t in (5, 6): return '(' + ', '.join(s.f(v + 4 + 4 * k) for k in range(2 if t == 5 else 3)) + ')'
        if t == 0xA: return s.struct(v, ind)
        if t == 0xC: return s.array(v, ind)
        if t == 0xD: return nm(v)
        if t in (0x1A, 0x1B): return '$' + nm(v)
        return '?type%x:%x' % (t, v)
    def struct(s, p, ind):
        head = s.u(p)
        assert head == 0x10000, 'struct head %x at %x' % (head, p)
        q, items = s.u(p + 4), []
        while q:
            fl, key, v, nxt = struct.unpack_from('<4I', s.d, q)
            t = (fl >> 8) & 0xFF
            t = {3: 1, 5: 2, 7: 3, 9: 4, 0xB: 5, 0xD: 6, 0x15: 0xA, 0x19: 0xC, 0x1B: 0xD, 0x35: 0x1A}.get(t, t if fl >> 8 & 0xFF else -1)
            val = s.value(t, v, ind + 1)
            items.append(f'{nm(key)}={val}' if key else val); q = nxt
        one = '{' + ' '.join(items) + '}'
        if len(one) < 120 and '\n' not in one: return one
        pad = '\n' + '    ' * (ind + 1)
        return '{' + pad + pad.join(items) + '\n' + '    ' * ind + '}'
    def array(s, p, ind):
        fl, n = s.u(p), s.u(p + 4); t = (fl >> 16) & 0xFF
        if not n or not t: return '[]'
        q = s.u(p + 8) if (n > 1 or t in (5, 6, 0xA, 0xC, 3, 4, 0x1C) and False) else p + 8
        vals = [s.value(t, s.u(q + 4 * k), ind + 1) for k in range(n)]
        one = '[' + ' '.join(vals) + ']'
        if len(one) < 120 and '\n' not in one: return one
        pad = '\n' + '    ' * (ind + 1)
        return '[' + pad + pad.join(vals) + '\n' + '    ' * ind + ']'

SIMPLE = {3: '{', 4: '}', 5: '[', 6: ']', 7: '=', 8: '.', 9: ',', 0xA: '-', 0xB: '+', 0xC: '/', 0xD: '*', 0xE: '(', 0xF: ')',
          0x12: '<', 0x13: '<=', 0x14: '>', 0x15: '>=', 0x2C: '<...>', 0x32: '||', 0x33: '&&', 0x34: '^', 0x39: 'NOT', 0x42: ':',
          0x20: 'begin', 0x21: 'repeat', 0x22: 'break', 0x25: 'if', 0x26: 'else', 0x27: 'elseif', 0x28: 'endif', 0x29: 'return',
          0x24: 'endscript', 0x3C: 'switch', 0x3D: 'endswitch', 0x3E: 'case', 0x3F: 'default', 0x36: 'randomrange2', 0x30: 'randomrange',
          0x4B: '$', 0x45: 'useheap', 0x31: '@'}

def script(b):
    out, p, ind, line = [], 0, 1, []
    u = lambda o: struct.unpack_from('<I', b, o)[0]
    def flush():
        nonlocal line, ind
        if line:
            w = line[0]
            if w in ('else', 'elseif', 'endif', 'repeat', 'endswitch', 'case', 'default'): ind = max(1, ind - 1)
            out.append('    ' * ind + ' '.join(line))
            if w in ('if', 'else', 'elseif', 'begin', 'switch', 'case', 'default'): ind += 1
        line = []
    labels = {}
    while p < len(b):
        if p in labels: line.append(labels[p])
        op = b[p]; p += 1
        if op == 1: flush()
        elif op == 0: break
        elif op == 2: flush(); p += 4
        elif op == 0x24: flush(); break
        elif op in (0x27, ): line.append('elseif'); p += 4
        elif op == 0x16: line.append(nm(u(p))); p += 4
        elif op in (0x17, 0x18): v = u(p); line.append(str(v - (1 << 32) if v >> 31 else v)); p += 4
        elif op == 0x1A: line.append('%g' % struct.unpack_from('<f', b, p)[0]); p += 4
        elif op in (0x1B, 0x1C):
            n = u(p); line.append(repr(b[p + 4:p + 4 + n].split(b'\0')[0].decode('latin1'))); p += 4 + n
        elif op == 0x4C:
            n = u(p); line.append(repr(b[p + 4:p + 4 + n].decode('utf-16-le', 'replace').rstrip('\0'))); p += 4 + n
        elif op == 0x1E: line.append('(%g, %g, %g)' % struct.unpack_from('<3f', b, p)); p += 12
        elif op == 0x1F: line.append('(%g, %g)' % struct.unpack_from('<2f', b, p)); p += 8
        elif op == 0x2D:
            line.append('<' + nm(u(p + 1)) + '>') if b[p] == 0x16 else line.append('<?>'); p += 5
        elif op == 0x2E: line.append('@jump'); p += 4
        elif op in (0x2F, 0x37, 0x40, 0x41):
            n = u(p); p += 4; w = struct.unpack_from('<%dH' % n, b, p); p += 2 * n
            for k in range(n): labels[p + 4 * k + 4 + u(p + 4 * k)] = '@*%d' % w[k]
            line.append('random(' + str(n) + ')'); p += 4 * n
        elif op == 0x47: line.append('if'); p += 2
        elif op == 0x48: line.append('else'); p += 2
        elif op == 0x49: p += 2
        elif op == 0x4A:
            n = struct.unpack_from('<H', b, p)[0]; p += 2; p = (p + 3) & ~3
            try: line.append(Data(b[p:p + n]).struct(0, ind))
            except Exception as e: line.append('{?? %s}' % e)
            p += n
        elif op in SIMPLE: line.append(SIMPLE[op])
        else: line.append('??%02x' % op)
    flush()
    return '\n'.join(out)

def qb(d):
    out, p, D = [], 28, Data(d)
    while p + 20 <= len(d):
        fl = D.u(p); t = (fl >> 16) & 0xFF
        if fl & 0xFFFF != 0x0400: raise ValueError('section %08x at %x' % (fl, p))
        key, v = D.u(p + 4), D.u(p + 12); p += 20
        if t == 7:
            size, comp = D.u(v + 4), D.u(v + 8); body = d[v + 12:v + 12 + comp]
            out.append(f'script {nm(key)}\n{script(lzss(body, size) if comp < size else body)}\nendscript\n')
            p = (v + 12 + comp + 3) & ~3
        else:
            out.append(f'{nm(key)} = {D.value(t, v, 0)}\n')
            if t in (1, 2, 0xD, 0x1A): continue
            nxt = p   # find the next section header after this one's data
            while nxt + 20 <= len(d):
                f = D.u(nxt)
                if f & 0xFF00FFFF == 0x0400 and D.u(nxt + 8) == D.u(p - 12) and D.u(nxt + 16) == 0: break
                nxt += 4
            p = nxt
    return '\n'.join(out)

if __name__ == '__main__':
    for l in open(sys.argv[1]): a, b = l.rstrip('\n').split('\t'); NAMES[int(a, 16)] = b
    ok = bad = 0
    for r, _, fs in os.walk(sys.argv[2]):
        for f in fs:
            if '.qb' not in f: continue
            src = os.path.join(r, f); dst = os.path.join(sys.argv[3], os.path.relpath(src, sys.argv[2])).replace('.qb.wpc', '.q')
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            try: open(dst, 'w').write(qb(open(src, 'rb').read())); ok += 1
            except Exception as e: bad += 1; print('FAIL', src, repr(e))
    print(ok, 'ok', bad, 'failed')
