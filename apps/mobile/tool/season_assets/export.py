"""Exports the holiday scenes from the canvas boards to WebP for the app.

Usage (from the repo root): python3 apps/mobile/tool/season_assets/export.py

The app shows a scene as one picture and moves only small sprites on top, so
weak phones never redraw the drawing itself. Everything that moves on the
board (petals, hanging lanterns) is left out of the picture; `SPRITES` lists
what is exported on its own. Positions are in the board's 390-wide units and
must match `lib/core/season/season_scenes.dart`.

Needs headless Chrome and Pillow with WebP.
"""
import pathlib
import re
import subprocess
import tempfile

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[4]
CANVAS = ROOT / 'docs/brand/canvas'
OUT = ROOT / 'apps/mobile/assets/season'
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
SCALE = 3
# Extra sky above the Overview scene, for tall status bars.
SKY = 60

SEASONS = {
    'tet': {'home': 'SeasonHomeTet', 'load': 'SeasonLoadTet'},
    'tet_dark': {'home': 'SeasonHomeTetDark', 'load': 'SeasonLoadTetDark'},
}
# asset: (board, x and y of the hanging point, box left, top, right, bottom)
SPRITES = {
    'tet_lantern_large': ('SeasonLoadTet', '352 50', (-34, 0, 34, 88)),
    'tet_lantern_small': ('SeasonLoadTet', '302 64', (-23, 0, 23, 57)),
    'tet_banner': ('SeasonHomeTet', '49 126', (-7, 0, 7, 46)),
    'tet_lantern_tiny': ('SeasonHomeTet', '195 152', (-15, -9, 15, 25)),
}


def group_end(html, start):
    depth = 0
    for m in re.finditer(r'<g\b[^>]*>|</g>', html[start:]):
        depth += 1 if m.group(0) != '</g>' else -1
        if depth == 0:
            return start + m.end()
    raise ValueError('unbalanced <g>')


def take(html, pattern):
    """Removes every `<g translate><g class=...>` matching, returns (rest, removed)."""
    removed = {}
    while m := re.search(pattern, html):
        end = group_end(html, m.start())
        removed.setdefault(m.group(1), html[m.start():end])
        html = html[:m.start()] + html[end:]
    return html, removed


def svgs(name):
    html = (CANVAS / f'{name}.dc.html').read_text()
    return re.findall(r'<svg[^>]*?position: absolute[^>]*>.*?</svg>', html, re.S)


def inner(svg):
    return re.sub(r'^<svg[^>]*>|</svg>$', '', svg)


def shot(jobs):
    """jobs: (asset, viewBox (x, y, w, h), svg body, css background or None)."""
    with tempfile.TemporaryDirectory() as tmp:
        for asset, (x, y, w, h), body, bg in jobs:
            page = pathlib.Path(tmp, asset + '.html')
            page.write_text(
                '<style>body{margin:0;background:%s}.mv{animation:none}</style>'
                '<svg xmlns="http://www.w3.org/2000/svg" style="display:block" '
                'width="%s" height="%s" viewBox="%s %s %s %s" fill="none">%s</svg>'
                % (bg or 'transparent', w, h, x, y, w, h, body)
            )
            png = pathlib.Path(tmp, asset + '.png')
            subprocess.run(
                [CHROME, '--headless=new', '--hide-scrollbars',
                 f'--force-device-scale-factor={SCALE}',
                 '--default-background-color=00000000',
                 f'--window-size={max(w, 500)},{h}', f'--screenshot={png}',
                 f'--user-data-dir={tmp}/chrome', page.as_uri()],
                check=True, capture_output=True, timeout=60)
            image = Image.open(png).crop((0, 0, w * SCALE, h * SCALE))
            target = OUT / f'{asset}.webp'
            if bg:
                image.convert('RGB').save(target, quality=86, method=6)
            else:
                image.save(target, quality=88, method=6)
            print(f'{target.name}: {w}x{h} {target.stat().st_size // 1024} KB')


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    sway = r'<g transform="translate\(([-\d. ]+)\)"><g class="mv sway"'
    fall = r'<g transform="translate\(([-\d. ]+)\)"><g class="mv fall"'
    wanted = {}
    for asset, (board, at, _) in SPRITES.items():
        wanted.setdefault(board.replace('Dark', ''), set()).add(at)
    found, jobs = {}, []
    for season, boards in SEASONS.items():
        for kind, board in boards.items():
            layers = svgs(board)
            scene = inner(layers[0])
            over = inner(layers[-1])
            defs = ''.join(re.findall(r'<defs>(.*?)</defs>', scene, re.S))
            keep = wanted[board.replace('Dark', '')]
            hung = r'<g transform="translate\((%s)\)"><g class="mv sway"' % '|'.join(map(re.escape, keep))
            scene, a = take(scene, hung)
            over, b = take(over, hung)
            for at, body in {**a, **b}.items():
                found[(board, at)] = f'<defs>{defs}</defs>{body}'
            if kind == 'home':
                sky = re.search(r'<linearGradient id="sky".*?stop-color="(#\w+)"', scene, re.S).group(1)
                jobs.append((f'{season}_overview', (0, -SKY, 390, 300 + SKY), scene, sky))
                # Petals resting on the balance card, y 168 to 252.
                jobs.append((f'{season}_card_petals', (0, 168, 390, 84), over, None))
            else:
                paper = re.search(r'overflow: hidden; background: (#\w+)', (CANVAS / f'{board}.dc.html').read_text()).group(1)
                jobs.append((f'{season}_loading', (0, 0, 390, 560), scene, paper))
                if season.endswith('_dark'):
                    continue  # the branch is the same in both themes
                branch, _ = take(over, fall)
                jobs.append((f'{season}_branch', (180, 0, 210, 140), f'<defs>{defs}</defs>{branch}', None))
    for asset, (board, at, (left, top, right, bottom)) in SPRITES.items():
        x, y = map(float, at.split())
        jobs.append((asset, (x + left, y + top, right - left, bottom - top), found[(board, at)], None))
    shot(jobs)


if __name__ == '__main__':
    main()
