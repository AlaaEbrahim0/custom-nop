#!/usr/bin/env python3
"""Batch-enhance imported catalog pictures with Real-ESRGAN, then store WebP.

Input CSV: picture_id,source_file  (from ImportCatalog --dump-picture-sources)
Output CSV: picture_id,webp_path   (consumed by ImportCatalog --update-images)

The animevideov3 model is the only one that fits the 4 GB GPU reliably; the
x4plus model OOMs in batch and is ~20x slower. Each image is upscaled 2x,
downscaled to --max-edge, and encoded as WebP.
"""
from __future__ import annotations

import argparse
import csv
import shutil
import subprocess
import sys
from pathlib import Path


def run(cmd: list[str], quiet: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        check=True,
        stdout=subprocess.DEVNULL if quiet else None,
        stderr=subprocess.DEVNULL if quiet else None,
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sources", required=True)
    parser.add_argument("--output-dir", default="catalog-import/images-webp")
    parser.add_argument("--manifest", default="/tmp/picture-webp.csv")
    parser.add_argument("--esrgan", default="/tmp/realesrgan/realesrgan-ncnn-vulkan")
    parser.add_argument("--models", default="/tmp/realesrgan/models")
    parser.add_argument("--model", default="realesr-animevideov3")
    parser.add_argument("--batch", type=int, default=50)
    parser.add_argument("--max-edge", type=int, default=1600)
    parser.add_argument("--quality", type=int, default=82)
    args = parser.parse_args()

    sources_path = Path(args.sources)
    if not sources_path.exists():
        print(f"missing sources CSV: {sources_path}", file=sys.stderr)
        return 1

    rows = list(csv.DictReader(sources_path.open(encoding="utf-8")))
    outdir = Path(args.output_dir)
    outdir.mkdir(parents=True, exist_ok=True)
    work = Path("/tmp/esrgan-work")

    done: set[str] = set()
    manifest = Path(args.manifest)
    if manifest.exists():
        for line in manifest.read_text(encoding="utf-8").splitlines()[1:]:
            pid = line.split(",", 1)[0]
            if pid.isdigit():
                done.add(pid)

    pending = [r for r in rows if r.get("picture_id", "").isdigit() and r["picture_id"] not in done]
    print(f"{len(pending)} pending of {len(rows)} source rows; {len(done)} already enhanced.")

    manifest.parent.mkdir(parents=True, exist_ok=True)
    write_header = not manifest.exists()
    with manifest.open("a", encoding="utf-8", newline="") as mf:
        if write_header:
            mf.write("picture_id,webp_path\n")

        total = len(rows)
        processed = len(done)

        for start in range(0, len(pending), args.batch):
            batch = pending[start:start + args.batch]
            bin_dir = work / "in"
            bout = work / "out"
            shutil.rmtree(bin_dir, ignore_errors=True)
            shutil.rmtree(bout, ignore_errors=True)
            bin_dir.mkdir(parents=True)
            bout.mkdir(parents=True)

            mapping: dict[str, Path] = {}
            for row in batch:
                pid = row["picture_id"]
                src = Path(row["source_file"])
                if not src.exists():
                    print(f"  missing source {src}", file=sys.stderr)
                    continue
                dst = bin_dir / f"{pid}{src.suffix.lower() or '.jpg'}"
                shutil.copy2(src, dst)
                mapping[pid] = src

            if not mapping:
                continue

            cmd = [
                args.esrgan, "-i", str(bin_dir), "-o", str(bout),
                "-n", args.model, "-s", "2", "-t", "0", "-j", "2:4:2",
                "-g", "1", "-m", args.models, "-f", "png",
            ]
            try:
                run(cmd)
            except subprocess.CalledProcessError:
                # One bad/OOM image can abort a whole batch; retry singly.
                print(f"  batch {start // args.batch + 1} failed; retrying images individually.", file=sys.stderr)
                for pid, src in mapping.items():
                    single_in = bin_dir / f"{pid}{src.suffix.lower() or '.jpg'}"
                    single_out = bout / f"{pid}.png"
                    try:
                        run([
                            args.esrgan, "-i", str(single_in), "-o", str(single_out),
                            "-n", args.model, "-s", "2", "-t", "0", "-j", "1:1:1",
                            "-g", "1", "-m", args.models, "-f", "png",
                        ])
                    except subprocess.CalledProcessError:
                        print(f"  enhancement failed for picture {pid}; using WebP re-encode.", file=sys.stderr)

            for pid, src in mapping.items():
                png = bout / f"{pid}.png"
                webp = outdir / f"{pid}.webp"
                source_for_webp = png if png.exists() else src
                run([
                    "magick", str(source_for_webp), "-auto-orient",
                    "-resize", f"{args.max_edge}x{args.max_edge}>",
                    "-strip", "-quality", str(args.quality),
                    "-define", "webp:method=6",
                    "-define", "webp:alpha-quality=90",
                    str(webp),
                ])
                mf.write(f"{pid},{webp.resolve()}\n")
            mf.flush()

            processed += len(mapping)
            print(f"  {processed}/{total} processed ({outdir})")
            shutil.rmtree(bin_dir, ignore_errors=True)
            shutil.rmtree(bout, ignore_errors=True)

    print("Enhancement complete.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
