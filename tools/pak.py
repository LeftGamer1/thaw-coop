"""THAW .pak/.pab reader. Usage: pak.py list <x.pak.wpc> | pak.py extract <x.pak.wpc> <outdir>
Entry: 8 u32 (type, offset from the entry, size, asset context, full-name crc, short-name crc, parent, flags),
then a 160-byte path when flags & 0x20. The list ends with type 0x2CB3EF3B (.last). With a .pab next to the .pak,
data offsets run on past the .pak's end into the .pab."""
import os, re, struct, sys
LAST = (0x2CB3EF3B, 0xB524565F)

def read(path):
    pak = open(path, 'rb').read()
    pab_path = re.sub(r'\.pak', '.pab', path)
    data = pak + (open(pab_path, 'rb').read() if pab_path != path and os.path.exists(pab_path) else b'')
    out, p = [], 0
    while p + 32 <= len(pak):
        t, off, size, ctx, full, short, parent, flags = struct.unpack_from('<8I', pak, p)
        if t in LAST: break
        start, name = p, None
        p += 32
        if flags & 0x20:
            name = pak[p:p + 160].split(b'\0')[0].decode('latin1'); p += 160
        out.append(dict(type=t, off=start + off, size=size, full=full, short=short, flags=flags,
                        name=name or f'{full:08x}.{t:08x}', data=data[start + off:start + off + size]))
    return out

if __name__ == '__main__':
    ents = read(sys.argv[2])
    for e in ents:
        if sys.argv[1] == 'list':
            print(f"{e['type']:08x} {e['off']:9d} {e['size']:8d} {e['flags']:03x} {len(e['data']) == e['size']} {e['name']}")
        else:
            rel = re.sub(r'^[a-zA-Z]:', '', e['name']).replace('\\', '/').lstrip('/')
            if '..' in rel.split('/'): raise SystemExit('bad path ' + rel)
            dst = os.path.join(sys.argv[3], rel); os.makedirs(os.path.dirname(dst) or '.', exist_ok=True)
            open(dst, 'wb').write(e['data'])
