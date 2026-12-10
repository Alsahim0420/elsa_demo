#!/usr/bin/env python3
"""Genera el icono de instalación y la pantalla de arranque nativa de
Android e iOS a partir del logo de ELSA (assets/logos/).

Uso (desde la raíz del proyecto):

    python3 tool/generate_app_icons.py

Necesita `rsvg-convert` y `magick` (brew install librsvg imagemagick).
No añade paquetes de Dart: todo sale del SVG y se escribe en android/ e ios/.

Decisiones:
- Fondo `bg.canvas` oscuro (#030700) y logo verde `color.logo` (#54CF00),
  como el tema por defecto de la app.
- Icono: el logo ocupa el 64 % del ancho en iOS y 48 de 108 dp en el
  icono adaptativo de Android (cabe en la máscara circular de 66 dp).
- Arranque: logo de 112 × 62 dp centrado 32 dp por encima del centro,
  igual que la vista «Cargando ELSA» de Flutter, para que no salte.
"""

from __future__ import annotations

import json
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOGO = ROOT / 'assets/logos/elsa-logo-verde-pantalla.svg'
ANDROID_RES = ROOT / 'android/app/src/main/res'
IOS_ASSETS = ROOT / 'ios/Runner/Assets.xcassets'

CANVAS = '#030700'  # bg.canvas (oscuro)
BRAND = '#54CF00'  # color.logo (oscuro)

# Caja del dibujo dentro del viewBox del SVG (sin el margen de 8 unidades).
GLYPH_X, GLYPH_Y = 139.328125, 343.921875
GLYPH_W, GLYPH_H = 1060.671875 - GLYPH_X, 856.078125 - GLYPH_Y

# Vista «Cargando ELSA»: logo de 62,4 de alto; debajo 24 + anillo de 40.
SPLASH_LOGO_H = 62.4
SPLASH_LOGO_W = SPLASH_LOGO_H * GLYPH_W / GLYPH_H
SPLASH_BELOW = 24 + 40


def logo_paths() -> list[str]:
    svg = LOGO.read_text()
    paths = re.findall(r'\sd="([^"]+)"', svg)
    if not paths:
        raise SystemExit(f'No hay trazos en {LOGO}')
    return [' '.join(p.split()) for p in paths]


PATHS = logo_paths()


# ── SVG → PNG ────────────────────────────────────────────────────────────
def glyph_svg(
    width: float,
    height: float,
    glyph_w: float,
    cx: float,
    cy: float,
    *,
    background: str | None,
    shape: str = 'square',
) -> str:
    """SVG de [width]×[height] con el logo de ancho [glyph_w] centrado en
    ([cx], [cy])."""
    s = glyph_w / GLYPH_W
    tx = cx - glyph_w / 2 - GLYPH_X * s
    ty = cy - GLYPH_H * s / 2 - GLYPH_Y * s
    bg = ''
    if background:
        if shape == 'circle':
            bg = (f'<circle cx="{width / 2}" cy="{height / 2}" '
                  f'r="{width / 2}" fill="{background}"/>')
        elif shape == 'rounded':
            bg = (f'<rect width="{width}" height="{height}" '
                  f'rx="{width * 0.1875}" fill="{background}"/>')
        else:
            bg = f'<rect width="{width}" height="{height}" fill="{background}"/>'
    body = ''.join(f'<path fill="{BRAND}" d="{d}"/>' for d in PATHS)
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" '
        f'width="{width}" height="{height}" viewBox="0 0 {width} {height}">'
        f'{bg}<g transform="translate({tx} {ty}) scale({s})">{body}</g></svg>'
    )


def render(svg: str, out: Path, px_w: int, px_h: int, *, opaque: bool) -> None:
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile('w', suffix='.svg', delete=False) as f:
        f.write(svg)
        src = f.name
    subprocess.run(
        ['rsvg-convert', '-w', str(px_w), '-h', str(px_h), src, '-o', str(out)],
        check=True,
    )
    # iOS rechaza iconos con canal alfa; los demás PNG se optimizan igual.
    args = ['magick', str(out), '-strip']
    if opaque:
        args += ['-background', CANVAS, '-alpha', 'remove', '-alpha', 'off']
    subprocess.run([*args, f'PNG32:{out}' if not opaque else f'PNG24:{out}'],
                   check=True)
    Path(src).unlink()


# ── iOS ──────────────────────────────────────────────────────────────────
def ios_icons() -> None:
    folder = IOS_ASSETS / 'AppIcon.appiconset'
    contents = json.loads((folder / 'Contents.json').read_text())
    master = glyph_svg(1024, 1024, 1024 * 0.64, 512, 512, background=CANVAS)
    for image in contents['images']:
        size = float(image['size'].split('x')[0])
        scale = int(image['scale'].rstrip('x'))
        px = round(size * scale)
        render(master, folder / image['filename'], px, px, opaque=True)


def ios_launch() -> None:
    folder = IOS_ASSETS / 'LaunchImage.imageset'
    w = SPLASH_LOGO_W
    h = SPLASH_LOGO_H + SPLASH_BELOW
    svg = glyph_svg(w, h, w, w / 2, SPLASH_LOGO_H / 2, background=None)
    for scale, name in ((1, 'LaunchImage.png'), (2, 'LaunchImage@2x.png'),
                        (3, 'LaunchImage@3x.png')):
        render(svg, folder / name, round(w * scale), round(h * scale),
               opaque=False)


# ── Android ──────────────────────────────────────────────────────────────
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def vector(size_w: float, size_h: float, glyph_w: float, cx: float, cy: float,
           color: str = BRAND) -> str:
    s = glyph_w / GLYPH_W
    paths = '\n'.join(
        f'            <path android:fillColor="{color}"\n'
        f'                android:pathData="{d}" />'
        for d in PATHS
    )
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Generado por tool/generate_app_icons.py: no editar a mano. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size_w:g}dp"
    android:height="{size_h:g}dp"
    android:viewportWidth="{size_w:g}"
    android:viewportHeight="{size_h:g}">
    <group
        android:translateX="{cx - glyph_w / 2:.4f}"
        android:translateY="{cy - GLYPH_H * s / 2:.4f}"
        android:scaleX="{s:.6f}"
        android:scaleY="{s:.6f}">
        <group
            android:translateX="{-GLYPH_X}"
            android:translateY="{-GLYPH_Y}">
{paths}
        </group>
    </group>
</vector>
'''


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def android() -> None:
    drawable = ANDROID_RES / 'drawable'
    # Icono adaptativo (API 26+): primer plano y monocromo (iconos con tema,
    # Android 13+) en 108 dp; el logo de 48 dp cabe en la zona segura.
    write(drawable / 'ic_launcher_foreground.xml', vector(108, 108, 48, 54, 54))
    write(drawable / 'ic_launcher_monochrome.xml',
          vector(108, 108, 48, 54, 54, color='#FFFFFFFF'))
    adaptive = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
'''
    write(ANDROID_RES / 'mipmap-anydpi-v26/ic_launcher.xml', adaptive)
    write(ANDROID_RES / 'mipmap-anydpi-v26/ic_launcher_round.xml', adaptive)

    # Respaldo en PNG (API 24–25): cuadrado redondeado y círculo de 48 dp.
    for name, density in DENSITIES.items():
        px = round(48 * density)
        for file, shape in (('ic_launcher.png', 'rounded'),
                            ('ic_launcher_round.png', 'circle')):
            svg = glyph_svg(px, px, px * 0.64, px / 2, px / 2,
                            background=CANVAS, shape=shape)
            render(svg, ANDROID_RES / f'mipmap-{name}' / file, px, px,
                   opaque=False)

    # Arranque hasta Android 11: logo como en «Cargando ELSA».
    w = SPLASH_LOGO_W
    h = SPLASH_LOGO_H + SPLASH_BELOW
    write(drawable / 'splash_logo.xml',
          vector(round(w, 2), round(h, 2), w, w / 2, SPLASH_LOGO_H / 2))
    # Android 12+: icono de 288 dp (zona visible: círculo de 192 dp).
    write(drawable / 'splash_icon.xml',
          vector(288, 288, w, 144, 144 - SPLASH_BELOW / 2))


def main() -> None:
    ios_icons()
    ios_launch()
    android()
    print('Iconos y arranque generados.')


if __name__ == '__main__':
    main()
