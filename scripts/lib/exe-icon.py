#!/usr/bin/env python3
"""Extract the best icon from a Windows .exe (PE resources), stdlib only.

Usage: exe-icon.py game.exe out-base
Writes out-base.png (if the icon is PNG-compressed) or out-base.ico, and
prints the path written. Exits 1 if the exe has no usable icon.
"""
import struct
import sys

RT_ICON, RT_GROUP_ICON = 3, 14
PNG_MAGIC = b"\x89PNG\r\n\x1a\n"


def parse(path):
    data = open(path, "rb").read()
    if data[:2] != b"MZ":
        raise ValueError("not a PE file")
    pe = struct.unpack_from("<I", data, 0x3C)[0]
    if data[pe:pe + 4] != b"PE\0\0":
        raise ValueError("missing PE signature")
    nsects, opt_size = struct.unpack_from("<H", data, pe + 6)[0], \
        struct.unpack_from("<H", data, pe + 20)[0]
    opt = pe + 24
    magic = struct.unpack_from("<H", data, opt)[0]
    dd_off = opt + (112 if magic == 0x20B else 96)
    rsrc_rva = struct.unpack_from("<I", data, dd_off + 2 * 8)[0]
    if not rsrc_rva:
        raise ValueError("no resource directory")
    sects = []
    sect0 = opt + opt_size
    for i in range(nsects):
        s = sect0 + i * 40
        vsize, va, rawsize, rawptr = struct.unpack_from("<IIII", data, s + 8)
        sects.append((va, max(vsize, rawsize), rawptr))

    def rva2off(rva):
        for va, size, raw in sects:
            if va <= rva < va + size:
                return rva - va + raw
        raise ValueError("rva outside sections")

    base = rva2off(rsrc_rva)

    def dir_entries(off):
        nnamed, nid = struct.unpack_from("<HH", data, base + off + 12)
        out = []
        for i in range(nnamed + nid):
            e = base + off + 16 + i * 8
            ident, val = struct.unpack_from("<II", data, e)
            out.append((ident, val))
        return out

    def first_data(off):
        """Descend subdirectories until a data entry, return (rva, size)."""
        ident, val = dir_entries(off)[0]
        while val & 0x80000000:
            ident, val = dir_entries(val & 0x7FFFFFFF)[0]
        rva, size = struct.unpack_from("<II", data, base + val)[:2]
        return rva, size

    types = {ident: val for ident, val in dir_entries(0)}
    if RT_GROUP_ICON not in types or RT_ICON not in types:
        raise ValueError("no icon resources")

    grp_rva, grp_size = first_data(types[RT_GROUP_ICON] & 0x7FFFFFFF)
    g = rva2off(grp_rva)
    count = struct.unpack_from("<H", data, g + 4)[0]
    best = None
    for i in range(count):
        e = g + 6 + i * 14
        w, h, _, _, planes, bits, size = struct.unpack_from("<BBBBHHI", data, e)
        icon_id = struct.unpack_from("<H", data, e + 12)[0]
        w = w or 256
        if best is None or (w, bits) > (best[0], best[1]):
            best = (w, h or 256, bits, planes, size, icon_id)
    w, h, bits, planes, size, icon_id = best

    icons = {ident: val for ident, val in dir_entries(types[RT_ICON] & 0x7FFFFFFF)}
    if icon_id not in icons:
        raise ValueError("icon id %d not found" % icon_id)
    img_rva, img_size = first_data(icons[icon_id] & 0x7FFFFFFF)
    img = data[rva2off(img_rva):rva2off(img_rva) + img_size]
    return w, h, bits, planes, img


def main():
    exe, out_base = sys.argv[1], sys.argv[2]
    w, h, bits, planes, img = parse(exe)
    if img[:8] == PNG_MAGIC:
        out = out_base + ".png"
        open(out, "wb").write(img)
    else:
        out = out_base + ".ico"
        hdr = struct.pack("<HHH", 0, 1, 1)
        entry = struct.pack("<BBBBHHII", w % 256, h % 256, 0, 0,
                            planes, bits, len(img), 22)
        open(out, "wb").write(hdr + entry + img)
    print(out)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print("exe-icon: %s" % e, file=sys.stderr)
        sys.exit(1)
