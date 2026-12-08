"""Joins PNG frames into an animated PNG (APNG) using only the standard library.

Usage: python make_apng.py <frames-dir> <fps> <out.png>
The pixel data of each frame is copied as-is (no re-encoding); identical
consecutive frames are merged into one longer frame.
"""
import os, struct, sys, zlib

SIG = b"\x89PNG\r\n\x1a\n"

def chunks(data):
    pos = 8
    while pos < len(data):
        length, = struct.unpack(">I", data[pos:pos + 4])
        kind = data[pos + 4:pos + 8]
        yield kind, data[pos + 8:pos + 8 + length]
        pos += 12 + length

def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)

frames_dir, fps, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
files = sorted(f for f in os.listdir(frames_dir) if f.endswith(".png"))

frames = []  # [ihdr, idat_bytes, repeat_count]
for name in files:
    data = open(os.path.join(frames_dir, name), "rb").read()
    assert data[:8] == SIG, name
    ihdr = idat = None
    idat = b""
    for kind, body in chunks(data):
        if kind == b"IHDR":
            ihdr = body
        elif kind == b"IDAT":
            idat += body
    if frames and frames[-1][1] == idat:
        frames[-1][2] += 1
    else:
        frames.append([ihdr, idat, 1])

ihdr = frames[0][0]
assert all(f[0] == ihdr for f in frames), "frames differ in size or format"
width, height = struct.unpack(">II", ihdr[:8])

seq = 0
parts = [SIG, chunk(b"IHDR", ihdr), chunk(b"acTL", struct.pack(">II", len(frames), 0))]
for index, (_, idat, repeat) in enumerate(frames):
    # fcTL: seq, w, h, x, y, delay_num, delay_den, dispose_op=none, blend_op=source
    parts.append(chunk(b"fcTL", struct.pack(">IIIIIHHBB", seq, width, height, 0, 0, repeat, fps, 0, 0)))
    seq += 1
    if index == 0:
        parts.append(chunk(b"IDAT", idat))
    else:
        parts.append(chunk(b"fdAT", struct.pack(">I", seq) + idat))
        seq += 1
parts.append(chunk(b"IEND", b""))
open(out, "wb").write(b"".join(parts))
print(f"{len(files)} frames -> {len(frames)} unique, {width}x{height}, {os.path.getsize(out) / 1e6:.1f} MB")
