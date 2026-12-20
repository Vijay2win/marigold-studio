#!/usr/bin/env python3
"""Generate the Marigold Studio app icon (1024x1024 PNG).

Design: a bold marigold bloom on a deep plum gradient. One strong
shape, high contrast, readable at home-screen size. Two green leaves
anchor the bottom; three small stars echo the in-app star rewards.
No text (Apple HIG: icons should not contain words).

Usage: python3 design/generate_icon.py
Writes MarigoldStudio/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
Requires Pillow.
"""
import math
import os

from PIL import Image, ImageDraw

S = 2048  # supersample, downscale at the end for smooth edges


def gradient(size, top, bottom):
    img = Image.new("RGB", (size, size), top)
    draw = ImageDraw.Draw(img)
    for y in range(size):
        t = y / size
        draw.line([(0, y), (size, y)],
                  fill=tuple(int(top[i] + (bottom[i] - top[i]) * t)
                             for i in range(3)))
    return img


def petal_layer(w, h, color):
    petal = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(petal)
    draw.ellipse([0, 0, w, h], fill=color + (255,))
    lighter = tuple(min(255, c + 28) for c in color)
    draw.ellipse([w * 0.18, h * 0.08, w * 0.82, h * 0.92],
                 fill=lighter + (255,))
    return petal


def marigold(img, cx, cy, radius):
    layers = [
        (16, 1.00, (232, 106, 47)),
        (14, 0.80, (240, 138, 47)),
        (12, 0.60, (245, 166, 35)),
        (10, 0.42, (245, 200, 66)),
    ]
    for layer_index, (count, scale, color) in enumerate(layers):
        pw, ph = int(radius * 0.52 * scale), int(radius * 0.95 * scale)
        base = petal_layer(pw, ph, color)
        for i in range(count):
            angle = 360 * i / count + layer_index * 11
            petal = base.rotate(-angle, expand=True, resample=Image.BICUBIC)
            a = math.radians(angle - 90)
            dist = radius * 0.52 * scale
            x, y = cx + math.cos(a) * dist, cy + math.sin(a) * dist
            img.alpha_composite(petal,
                                (int(x - petal.width / 2),
                                 int(y - petal.height / 2)))
    draw = ImageDraw.Draw(img, "RGBA")
    r = radius * 0.30
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(201, 98, 26, 255))
    for i in range(46):  # seed dots in a golden-angle spiral
        a = i * 2.39996
        rr = r * 0.88 * math.sqrt(i / 46)
        x, y = cx + math.cos(a) * rr, cy + math.sin(a) * rr
        s = radius * 0.035
        draw.ellipse([x - s, y - s, x + s, y + s], fill=(245, 183, 49, 255))


def leaf(img, cx, cy, length, angle, color=(59, 158, 120)):
    shape = Image.new("RGBA", (length, length // 2), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shape)
    draw.polygon([(0, length // 4), (length * 0.55, 0),
                  (length, length // 4), (length * 0.55, length // 2)],
                 fill=color + (255,))
    draw.line([(length * 0.06, length // 4), (length * 0.94, length // 4)],
              fill=(38, 110, 82, 255), width=10)
    shape = shape.rotate(angle, expand=True, resample=Image.BICUBIC)
    img.alpha_composite(shape, (int(cx - shape.width / 2),
                                int(cy - shape.height / 2)))


def star(draw, cx, cy, r, color):
    points = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rad = r if i % 2 == 0 else r * 0.45
        points.append((cx + math.cos(a) * rad, cy + math.sin(a) * rad))
    draw.polygon(points, fill=color + (255,))


def main():
    img = gradient(S, (74, 52, 110), (45, 38, 56)).convert("RGBA")
    leaf(img, S * 0.30, S * 0.78, 760, -28)
    leaf(img, S * 0.70, S * 0.78, 760, 208)
    marigold(img, S * 0.5, S * 0.48, 760)
    draw = ImageDraw.Draw(img, "RGBA")
    star(draw, S * 0.16, S * 0.16, 86, (245, 200, 66))
    star(draw, S * 0.86, S * 0.20, 62, (252, 234, 241))
    star(draw, S * 0.82, S * 0.82, 52, (245, 200, 66))

    icon = img.convert("RGB").resize((1024, 1024), Image.LANCZOS)
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = os.path.join(
        root, "MarigoldStudio", "Resources", "Assets.xcassets",
        "AppIcon.appiconset", "AppIcon.png")
    icon.save(out)
    print("wrote", out)


if __name__ == "__main__":
    main()
