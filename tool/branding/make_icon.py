"""Dessine l'icône de Revizz (tête de renard) et écrit les fichiers Android.

Lancer depuis la racine du repo : python3 tool/branding/make_icon.py
Produit : icônes classiques (mipmap-*/ic_launcher.png), icône adaptative
(fond + premier plan + version monochrome pour les icônes à thème) et
assets/branding/icon.png (512 px, pour le README et la page de release).
"""
import os

from PIL import Image, ImageDraw

FOX = (255, 122, 26)
FOX_DARK = (214, 84, 10)
NIGHT_TOP = (64, 44, 122)
NIGHT_BOTTOM = (36, 24, 74)
CREAM = (255, 244, 230)
INK = (36, 24, 50)
S = 4  # suréchantillonnage, pour des bords lisses

RES = "android/app/src/main/res"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def fox(size, color=None):
    """Tête de renard centrée sur un calque transparent de `size` px."""
    n = size * S
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    k = n / 1024

    def p(*pts):
        return [(x * k, y * k) for x, y in pts]

    def mirror(pts):
        return [(1024 - x, y) for x, y in pts]

    def col(c):
        return color or c

    ear = [(250, 380), (300, 130), (470, 300)]
    inner = [(290, 350), (318, 205), (420, 305)]
    for shape, c in ((ear, FOX), (inner, INK)):
        d.polygon(p(*shape), fill=col(c))
        d.polygon(p(*mirror(shape)), fill=col(c))
    head = [(240, 330), (512, 270), (784, 330), (860, 540), (512, 860), (164, 540)]
    d.polygon(p(*head), fill=col(FOX))
    if color is None:
        cheek = [(164, 540), (420, 590), (512, 700), (604, 590), (860, 540), (512, 860)]
        d.polygon(p(*cheek), fill=CREAM)
        brow = [(512, 300), (560, 330), (512, 520), (464, 330)]
        d.polygon(p(*brow), fill=FOX_DARK)
        for cx in (392, 632):
            d.ellipse(p((cx - 40, 440), (cx + 40, 520)), fill=INK)
            d.ellipse(p((cx - 4, 452), (cx + 18, 474)), fill=(255, 255, 255))
        d.polygon(p((462, 730), (562, 730), (512, 790)), fill=INK)
    return img.resize((size, size), Image.LANCZOS)


def background(size, radius=0):
    n = size * S
    img = Image.new("RGBA", (n, n))
    d = ImageDraw.Draw(img)
    for y in range(n):
        t = y / n
        c = tuple(round(a + (b - a) * t) for a, b in zip(NIGHT_TOP, NIGHT_BOTTOM))
        d.line([(0, y), (n, y)], fill=c)
    if radius:
        mask = Image.new("L", (n, n), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, n - 1, n - 1], radius * S, fill=255)
        img.putalpha(mask)
    return img.resize((size, size), Image.LANCZOS)


def legacy(size):
    """Icône classique (avant Android 8) : carré arrondi, renard à 80 %."""
    img = background(size, radius=round(size * 0.22))
    f = fox(round(size * 0.8))
    off = (size - f.width) // 2
    img.alpha_composite(f, (off, off))
    return img


def layer(size, color=None):
    """Premier plan adaptatif : 108 dp, le renard tient dans la zone sûre."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    f = fox(round(size * 0.62), color)
    off = (size - f.width) // 2
    img.alpha_composite(f, (off, off))
    return img


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)


def main():
    for name, scale in DENSITIES.items():
        save(legacy(round(48 * scale)), f"{RES}/mipmap-{name}/ic_launcher.png")
        save(layer(round(108 * scale)), f"{RES}/mipmap-{name}/ic_launcher_foreground.png")
        save(layer(round(108 * scale), (255, 255, 255)),
             f"{RES}/mipmap-{name}/ic_launcher_monochrome.png")
        save(background(round(108 * scale)), f"{RES}/mipmap-{name}/ic_launcher_background.png")
    os.makedirs(f"{RES}/mipmap-anydpi-v26", exist_ok=True)
    with open(f"{RES}/mipmap-anydpi-v26/ic_launcher.xml", "w") as out:
        out.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
            '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
            '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
            '</adaptive-icon>\n')
    save(legacy(512), "assets/branding/icon.png")
    print("Icônes écrites")


if __name__ == "__main__":
    main()
