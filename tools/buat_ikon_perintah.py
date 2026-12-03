"""Ikon perintah HUD (glyph putih 64 × 64 di atas transparan), buatan sendiri.

✅ User 2026-12-03 ("terapkan semuanya", acuan HUD Sanctuary: Shattered Sun): panel Orders jadi grid tombol bulat
berikon tanpa teks, warna latar per kategori diatur di `LuaUI/hud.lua`. Hasil: `game/RTSPC.sdd/LuaUI/ikon_perintah/`.

    python tools/buat_ikon_perintah.py
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "game/RTSPC.sdd/LuaUI/ikon_perintah"
S = 256  # digambar 4x lalu diperkecil supaya tepinya halus
W = (255, 255, 255, 255)


def kanvas():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def p(x, y):
    return (x * S, y * S)


def garis(d, pts, w=.085):
    d.line([p(*q) for q in pts], fill=W, width=int(w * S), joint="curve")
    for q in (pts[0], pts[-1]):
        r = w * S / 2
        d.ellipse((q[0] * S - r, q[1] * S - r, q[0] * S + r, q[1] * S + r), fill=W)


def poli(d, pts):
    d.polygon([p(*q) for q in pts], fill=W)


def busur(d, cx, cy, r, a0, a1, w=.085):
    d.arc((p(cx - r, cy - r), p(cx + r, cy + r)), a0, a1, fill=W, width=int(w * S))


def kepala(d, x, y, sudut, ukuran=.13):
    """Mata panah segitiga di (x, y) menghadap `sudut` derajat (0 = kanan, 90 = bawah)."""
    a = math.radians(sudut)
    ujung = (x + math.cos(a) * ukuran * .6, y + math.sin(a) * ukuran * .6)
    kiri = (x + math.cos(a + 2.4) * ukuran, y + math.sin(a + 2.4) * ukuran)
    kanan = (x + math.cos(a - 2.4) * ukuran, y + math.sin(a - 2.4) * ukuran)
    poli(d, [ujung, kiri, kanan])


def bidik(d, cx=.5, cy=.5, r=.26):
    busur(d, cx, cy, r, 0, 360)
    for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
        garis(d, [(cx + dx * (r - .1), cy + dy * (r - .1)), (cx + dx * (r + .12), cy + dy * (r + .12))])


def move(d):
    garis(d, [(.24, .76), (.68, .32)], .1)
    kepala(d, .7, .3, -45, .26)


def attack(d):
    bidik(d)
    d.ellipse((p(.45, .45), p(.55, .55)), fill=W)


def fight(d):
    garis(d, [(.16, .5), (.52, .5)], .09)
    kepala(d, .55, .5, 0, .2)
    bidik(d, .72, .5, .14)


def patrol(d):
    busur(d, .5, .5, .27, 200, 340)
    busur(d, .5, .5, .27, 20, 160)
    kepala(d, .76, .42, 80, .2)
    kepala(d, .24, .58, 260, .2)


def guard(d):
    poli(d, [(.5, .14), (.8, .26), (.76, .56), (.5, .86), (.24, .56), (.2, .26)])
    d.polygon([p(.5, .28), p(.66, .35), p(.63, .54), p(.5, .71), p(.37, .54), p(.34, .35)], fill=(0, 0, 0, 0))


def repair(d):
    garis(d, [(.5, .2), (.5, .8)], .16)
    garis(d, [(.2, .5), (.8, .5)], .16)


def reclaim(d):
    garis(d, [(.5, .14), (.5, .5)], .1)
    kepala(d, .5, .54, 90, .24)
    garis(d, [(.2, .52), (.2, .82), (.8, .82), (.8, .52)], .09)


def stop(d):
    d.rounded_rectangle((p(.25, .25), p(.75, .75)), radius=.06 * S, fill=W)


def wait(d):
    d.rounded_rectangle((p(.26, .22), p(.42, .78)), radius=.04 * S, fill=W)
    d.rounded_rectangle((p(.58, .22), p(.74, .78)), radius=.04 * S, fill=W)


def onoff(d):
    busur(d, .5, .54, .27, -50, 230, .1)
    garis(d, [(.5, .16), (.5, .5)], .1)


def fire_state(d):
    poli(d, [(.5, .12), (.66, .44), (.6, .44), (.6, .86), (.4, .86), (.4, .44), (.34, .44)])


def move_state(d):
    for sudut in (0, 90, 180, 270):
        a = math.radians(sudut)
        garis(d, [(.5 + math.cos(a) * .1, .5 + math.sin(a) * .1), (.5 + math.cos(a) * .3, .5 + math.sin(a) * .3)], .08)
        kepala(d, .5 + math.cos(a) * .3, .5 + math.sin(a) * .3, sudut, .17)


def repeat(d):
    busur(d, .5, .5, .26, 30, 330, .09)
    kepala(d, .72, .37, 115, .22)


def rally(d):
    garis(d, [(.32, .14), (.32, .86)], .08)
    poli(d, [(.34, .16), (.78, .3), (.34, .46)])


IKON = {"move": move, "attack": attack, "fight": fight, "patrol": patrol, "guard": guard, "repair": repair,
        "reclaim": reclaim, "stop": stop, "wait": wait, "onoff": onoff, "fire_state": fire_state,
        "move_state": move_state, "repeat": repeat, "rally": rally}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for nama, gambar in IKON.items():
        im, d = kanvas()
        gambar(d)
        im.resize((64, 64), Image.LANCZOS).save(OUT / f"{nama}.png")
    lembar = Image.new("RGBA", (64 * len(IKON), 64), (40, 50, 60, 255))
    for i, nama in enumerate(IKON):
        ikon = Image.open(OUT / f"{nama}.png")
        lembar.alpha_composite(ikon, (64 * i, 0))
    lembar.save(ROOT / ".cache/ikon-perintah-lembar.png")
    print("ikon:", len(IKON), OUT)


if __name__ == "__main__":
    main()
