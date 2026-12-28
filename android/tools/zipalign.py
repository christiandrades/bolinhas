"""Alinha em 4 bytes os arquivos guardados sem compressão (como o zipalign)."""
import sys, zipfile

def realign(src, dst, extra_files=()):
    with zipfile.ZipFile(src) as zin, open(dst, 'wb') as raw:
        zout = zipfile.ZipFile(raw, 'w')
        items = [(i, zin.read(i.filename)) for i in zin.infolist()]
        for name, data, method in extra_files:
            zi = zipfile.ZipInfo(name, date_time=(2008, 1, 1, 0, 0, 0))
            zi.compress_type = method
            items.append((zi, data))
        for info, data in items:
            zi = zipfile.ZipInfo(info.filename, date_time=(2008, 1, 1, 0, 0, 0))
            zi.compress_type = info.compress_type
            zi.external_attr = 0
            zi.extra = b''
            if zi.compress_type == zipfile.ZIP_STORED:
                header = 30 + len(zi.filename.encode('utf-8'))
                pad = (-(raw.tell() + header)) % 4
                zi.extra = b'\x00' * pad
            zout.writestr(zi, data)
        zout.close()

def check(path):
    bad = []
    with open(path, 'rb') as f, zipfile.ZipFile(path) as z:
        for i in z.infolist():
            if i.compress_type != zipfile.ZIP_STORED:
                continue
            f.seek(i.header_offset + 26)
            n = int.from_bytes(f.read(2), 'little'); e = int.from_bytes(f.read(2), 'little')
            off = i.header_offset + 30 + n + e
            if off % 4:
                bad.append((i.filename, off))
    return bad

if __name__ == '__main__':
    if sys.argv[1] == 'check':
        bad = check(sys.argv[2])
        print('alinhado' if not bad else f'DESALINHADO: {bad}')
        sys.exit(1 if bad else 0)
    src, dst, dex = sys.argv[1:4]
    realign(src, dst, [('classes.dex', open(dex, 'rb').read(), zipfile.ZIP_DEFLATED)])
