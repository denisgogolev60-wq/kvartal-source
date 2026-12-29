#!/usr/bin/env python3
"""Rewrite an exported APK so assets/assets/big/city.big is ZIP Stored.

Godot 4.5.2 stores .pck, .ctex and a few other already-compressed types
uncompressed, but deflates every other asset, including .big. The original
Kvartal APK keeps city.big Stored so the phone can seek inside the file.
Run this after a normal Godot export, then zipalign and sign again.
"""

import argparse
import os
import shutil
import tempfile
import zipfile


BIG_NAME = "assets/assets/big/city.big"


def rewrite(src: str, dst: str) -> None:
    with zipfile.ZipFile(src, "r") as zin, zipfile.ZipFile(dst, "w") as zout:
        found = False
        for info in zin.infolist():
            data = zin.read(info.filename)
            out = zipfile.ZipInfo(filename=info.filename, date_time=info.date_time)
            out.compress_type = (
                zipfile.ZIP_STORED if info.filename == BIG_NAME else info.compress_type
            )
            out.external_attr = info.external_attr
            out.create_system = info.create_system
            if info.filename == BIG_NAME:
                found = True
                out.compress_type = zipfile.ZIP_STORED
            zout.writestr(out, data)
        if not found:
            raise SystemExit(f"{BIG_NAME} is missing from {src}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("apk")
    parser.add_argument("-o", "--output", help="output APK (default: replace input)")
    args = parser.parse_args()
    src = os.path.abspath(args.apk)
    dst = os.path.abspath(args.output) if args.output else src
    fd, tmp = tempfile.mkstemp(suffix=".apk")
    os.close(fd)
    try:
        rewrite(src, tmp)
        shutil.move(tmp, dst)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)
    with zipfile.ZipFile(dst) as z:
        info = z.getinfo(BIG_NAME)
        if info.compress_type != zipfile.ZIP_STORED:
            raise SystemExit("city.big is still compressed")
        print(f"{BIG_NAME}: Stored, {info.file_size} bytes")


if __name__ == "__main__":
    main()
