"""把 AI 生成的剧情背景大图压成网页版可用的 WebP。

原始 2688x1536 PNG 每张约 4~6 MB，四张直接进包会让网页版臃肿；
统一裁成 16:9 的 1280x720 并转成 WebP（质量 78），单张约 100 KB。
"""
import glob
import os
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art" / "story_raw"
DST = ROOT / "art" / "story"


def main() -> None:
    DST.mkdir(parents=True, exist_ok=True)
    for path in sorted(glob.glob(str(SRC / "*.png"))):
        im = Image.open(path).convert("RGB")
        w, h = im.size
        target = 16.0 / 9.0
        if w / h > target:
            new_w = int(round(h * target))
            left = (w - new_w) // 2
            im = im.crop((left, 0, left + new_w, h))
        elif w / h < target:
            new_h = int(round(w / target))
            top = (h - new_h) // 2
            im = im.crop((0, top, w, top + new_h))
        im = im.resize((1280, 720), Image.Resampling.LANCZOS)
        out = DST / (Path(path).stem + ".webp")
        im.save(out, "WEBP", quality=78, method=6)
        print("%-20s %7.1f KB" % (out.name, os.path.getsize(out) / 1024))


if __name__ == "__main__":
    main()
