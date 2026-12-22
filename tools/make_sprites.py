"""把绿幕立绘抠成透明背景精灵，裁掉四周空白并缩放到统一高度。

绿幕判定用「绿色显著高于红蓝」的色键，并从四边 flood-fill，
只移除与画面边缘连通的背景，避免误抠角色身上的绿色点缀。
边缘再做一次去绿溢色（despill），避免放大后镶绿边。
"""
import os
from collections import deque
from PIL import Image

RAW = "D:/1/art/sprites_raw"
OUT = "D:/1/art/sprites"
TARGET_H = 256


def is_green(r: int, g: int, b: int) -> bool:
    return g > 90 and g - r > 55 and g - b > 55 and g > int((r + b) * 0.9)


def chroma_key(im: Image.Image) -> Image.Image:
    rgba = im.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    green = bytearray(w * h)
    for y in range(h):
        row = y * w
        for x in range(w):
            r, g, b, _ = px[x, y]
            if is_green(r, g, b):
                green[row + x] = 1
    # 从四条边做 flood-fill，只标记与外界连通的绿幕。
    visited = bytearray(w * h)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            idx = y * w + x
            if green[idx] and not visited[idx]:
                visited[idx] = 1
                q.append(idx)
    for y in range(h):
        for x in (0, w - 1):
            idx = y * w + x
            if green[idx] and not visited[idx]:
                visited[idx] = 1
                q.append(idx)
    while q:
        idx = q.popleft()
        x, y = idx % w, idx // w
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < w and 0 <= ny < h:
                nidx = ny * w + nx
                if green[nidx] and not visited[nidx]:
                    visited[nidx] = 1
                    q.append(nidx)
    # 擦除背景；对紧贴背景的像素做柔化与去绿溢色。
    for y in range(h):
        row = y * w
        for x in range(w):
            idx = row + x
            if visited[idx]:
                px[x, y] = (0, 0, 0, 0)
                continue
            r, g, b, a = px[x, y]
            near = False
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < w and 0 <= ny < h and visited[ny * w + nx]:
                    near = True
                    break
            if near and g > max(r, b):
                g = max(r, b)
                px[x, y] = (r, g, b, a)
    return rgba


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for name in sorted(os.listdir(RAW)):
        if not name.endswith(".png"):
            continue
        src = os.path.join(RAW, name)
        im = chroma_key(Image.open(src))
        bbox = im.getbbox()
        if bbox is None:
            print("  [跳过] 无内容:", name)
            continue
        im = im.crop(bbox)
        ratio = TARGET_H / float(im.height)
        new_w = max(1, int(round(im.width * ratio)))
        im = im.resize((new_w, TARGET_H), Image.Resampling.LANCZOS)
        dst = os.path.join(OUT, name)
        im.save(dst, "PNG", optimize=True)
        print("  %-18s %s -> %dx%d  %d KB" % (
            name, bbox, new_w, TARGET_H, os.path.getsize(dst) // 1024))


if __name__ == "__main__":
    main()
