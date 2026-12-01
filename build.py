"""Compiles the .hlsl pixel shaders with Microsoft's fxc and packs each into a Source .vcs file."""
import glob, os, struct, subprocess, sys, zlib


def find_fxc():
    found = glob.glob(r"C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64\fxc.exe")
    if not found:
        sys.exit("fxc.exe not found (this script is meant for a GitHub windows runner)")
    return max(found, key=lambda p: [int(n) for n in p.split("\\")[-3].split(".")])


def pack_vcs(bytecode, source_crc):
    """VCS version 6 holding a single shader with no combos, stored uncompressed."""
    body = struct.pack("<II", 0, len(bytecode)) + bytecode      # dynamic combo id, size, code
    block = struct.pack("<I", 0x80000000 | len(body)) + body + struct.pack("<I", 0xFFFFFFFF)
    start = 7 * 4 + 2 * 8 + 4                                   # header, 2 records, duplicate count
    header = struct.pack("<iiiIIII", 6, 1, 1, 0, 0, 2, source_crc)
    records = struct.pack("<IIII", 0, start, 0xFFFFFFFF, start + len(block))
    return header + records + struct.pack("<I", 0) + block


def main():
    fxc, failed = find_fxc(), []
    os.makedirs("shaders/fxc", exist_ok=True)
    sources = sorted(glob.glob("*_ps20b.hlsl"))
    if not sources:
        sys.exit("no *_ps20b.hlsl files found in the repository root")
    for src in sources:
        name = src[:-5]
        obj = name + ".cso"
        result = subprocess.run([fxc, "/nologo", "/O3", "/T", "ps_2_b", "/E", "main", "/Fo", obj, src])
        if result.returncode:
            failed.append(src)
            continue
        with open(obj, "rb") as f:
            code = f.read()
        with open(src, "rb") as f:
            crc = zlib.crc32(f.read())
        with open(f"shaders/fxc/{name}.vcs", "wb") as f:
            f.write(pack_vcs(code, crc))
        print("built", name + ".vcs")
    if failed:
        sys.exit("FAILED: " + ", ".join(failed))


if __name__ == "__main__":
    main()
