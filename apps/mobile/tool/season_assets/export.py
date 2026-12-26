"""Exports the holiday scenes from the canvas boards to WebP for the app.

Usage (from the repo root): python3 apps/mobile/tool/season_assets/export.py [name...]
With names, only the pictures whose file name starts with one of them.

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
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[4]
CANVAS = ROOT / 'docs/brand/canvas'
OUT = ROOT / 'apps/mobile/assets/season'
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
SCALE = 3
# Extra sky above the Overview scene, for tall status bars.
SKY = 60

# Board to pictures. `behind`: what moves behind the hills, which then become a
# second, transparent picture. `strip`: things resting on the balance card.
# `top`: the area of the still things in the loading screen's top corner.
CORNER = (180, 0, 210, 140)
NIGHT = (0, 0, 390, 330)
HOMES = {
    'new_year': dict(board='SeasonHomeNewYear', behind=True),
    'new_year_dark': dict(board='SeasonHomeNewYearDark', behind=True),
    'tet': dict(board='SeasonHomeTet', strip=True),
    'tet_dark': dict(board='SeasonHomeTetDark', strip=True),
    'national': dict(board='SeasonHomeNational', behind=True, strip=True),
    'national_dark': dict(board='SeasonHomeNationalDark', behind=True, strip=True),
    'mid_autumn': dict(board='SeasonHomeTrungThu'),
    'mid_autumn_dark': dict(board='SeasonHomeTrungThuDark'),
    'christmas': dict(board='SeasonHomeNoel', strip=True),
    'christmas_dark': dict(board='SeasonHomeNoelDark', strip=True),
}
LOADS = {
    'new_year': dict(board='SeasonLoadNewYear', top=NIGHT),
    'tet': dict(board='SeasonLoadTet', top=CORNER),
    'tet_dark': dict(board='SeasonLoadTetDark'),
    'national': dict(board='SeasonLoadNational'),
    'national_dark': dict(board='SeasonLoadNationalDark', top=NIGHT),
    'mid_autumn': dict(board='SeasonLoadTrungThu', top=NIGHT),
    'christmas': dict(board='SeasonLoadNoel', top=CORNER),
    'christmas_dark': dict(board='SeasonLoadNoelDark', top=NIGHT),
}
# What moves, by board (dark boards share the light one's list): the hanging
# points left out of the pictures.
MOVING = {
    'SeasonLoadTet': ['352 50', '302 64'],
    'SeasonHomeTet': ['49 126', '195 152'],
    'SeasonLoadNewYear': ['318 86', '222 52', '70 84', '268 136', '140 150'],
    'SeasonHomeNewYear': ['226 130', '150 136', '306 128', '38 130', '372 142'],
    'SeasonLoadNational': ['1 -138', '212 396.1', '299 383.5', '229 370.1', '275 364.8',
                           '92 96', '156 66', '52 136', 'bamboo'],
    'SeasonHomeNational': ['1 -138', '341 131', '164 153.8', '196 151.9', '228 152.8',
                           '150 116', '176 110', 'drum'],
    'SeasonLoadTrungThu': ['346 -4', '286 -4'],
    'SeasonHomeTrungThu': ['312 128', '372 154'],
    'SeasonLoadNoel': ['338 52', '286 50', '374 92', '240 46'],
}
# asset: (board, hanging point, its position, box left, top, right, bottom)
SPRITES = {
    'tet_lantern_large': ('SeasonLoadTet', '352 50', None, (-34, 0, 34, 88)),
    'tet_lantern_small': ('SeasonLoadTet', '302 64', None, (-23, 0, 23, 57)),
    'tet_banner': ('SeasonHomeTet', '49 126', None, (-7, 0, 7, 46)),
    'tet_lantern_tiny': ('SeasonHomeTet', '195 152', None, (-15, -9, 15, 25)),
    'new_year_pink': ('SeasonLoadNewYear', '318 86', None, (-68, -68, 68, 68)),
    'new_year_sky': ('SeasonLoadNewYear', '222 52', None, (-38, -38, 38, 38)),
    'new_year_violet': ('SeasonLoadNewYear', '70 84', None, (-43, -43, 43, 43)),
    'new_year_gold': ('SeasonLoadNewYear', '268 136', None, (-78, -78, 78, 78)),
    'new_year_blue': ('SeasonLoadNewYear', '140 150', None, (-48, -48, 48, 48)),
    'new_year_day_gold': ('SeasonHomeNewYear', '226 130', None, (-32, -32, 32, 32)),
    'new_year_day_blue': ('SeasonHomeNewYear', '150 136', None, (-23, -23, 23, 23)),
    'new_year_day_pink': ('SeasonHomeNewYear', '306 128', None, (-25, -25, 25, 25)),
    'new_year_day_violet': ('SeasonHomeNewYear', '38 130', None, (-20, -20, 20, 20)),
    'new_year_day_sky': ('SeasonHomeNewYear', '372 142', None, (-17, -17, 17, 17)),
    'national_flag': ('SeasonLoadNational', '1 -138', None, (-1, -6, 52, 39)),
    'national_bird': ('SeasonLoadNational', '92 96', None, (-42, -28, 42, 26)),
    'national_bamboo': ('SeasonLoadNational', 'bamboo', (390, 0), (-162, -14, 14, 142)),
    'national_dark_bamboo': ('SeasonLoadNationalDark', 'bamboo', (390, 0), (-162, -14, 14, 142)),
    'national_drum': ('SeasonHomeNational', 'drum', (250, 136), (-56, -56, 56, 56)),
    'national_dark_drum': ('SeasonHomeNationalDark', 'drum', (250, 136), (-56, -56, 56, 56)),
    'mid_autumn_star_large': ('SeasonLoadTrungThu', '346 -4', None, (-54, 0, 54, 124)),
    'mid_autumn_star_small': ('SeasonLoadTrungThu', '286 -4', None, (-33, 0, 33, 72)),
    'mid_autumn_star_tiny': ('SeasonHomeTrungThu', '312 128', None, (-24, -14, 24, 34)),
    'christmas_red': ('SeasonLoadNoel', '338 52', None, (-14, -2, 14, 43)),
    'christmas_gold': ('SeasonLoadNoel', '286 50', None, (-11, -2, 11, 46)),
    'christmas_blue': ('SeasonLoadNoel', '374 92', None, (-10, -2, 10, 37)),
    'christmas_red_small': ('SeasonLoadNoel', '240 46', None, (-9, -2, 9, 27)),
}
SPECIAL = {
    'bamboo': r'<g class="mv sway" style="transform-origin:390px 0">',
    'drum': r'<g class="mv aspin"',
}


def group_end(html, start):
    depth = 0
    for m in re.finditer(r'<g\b[^>]*>|</g>', html[start:]):
        depth += 1 if m.group(0) != '</g>' else -1
        if depth == 0:
            return start + m.end()
    raise ValueError('unbalanced <g>')


def take(html, pattern):
    """Removes every group matching; returns (rest, first removed, its place)."""
    first, place = None, None
    while m := re.search(pattern, html):
        end = group_end(html, m.start())
        if first is None:
            first, place = html[m.start():end], m.start()
        html = html[:m.start()] + html[end:]
    return html, first, place


def hung(at):
    return SPECIAL.get(at) or (
        r'<g transform="translate\(%s\)[^"]*"><g class="mv ' % re.escape(at))


def svgs(name):
    html = (CANVAS / f'{name}.dc.html').read_text()
    return re.findall(r'<svg[^>]*?position: absolute[^>]*>.*?</svg>', html, re.S)


def inner(svg):
    return re.sub(r'^<svg[^>]*>|</svg>$', '', svg)


def read(board):
    """(defs, bottom layer, top layer or '', {hanging point: drawing})."""
    layers = svgs(board)
    scene = inner(layers[0])
    # The middle layer of the Overview boards is particles: the app draws them.
    over = inner(layers[-1]) if len(layers) > 1 and 'z-index: -1; display: block; pointer' not in layers[-1] else ''
    defs = ''.join(re.findall(r'<defs>(.*?)</defs>', scene, re.S))
    scene = re.sub(r'<defs>.*?</defs>', '', scene, count=1, flags=re.S)
    parts, split = {}, len(scene)
    for at in MOVING.get(board.replace('Dark', ''), []):
        scene, a, place = take(scene, hung(at))
        over, b, _ = take(over, hung(at))
        if not (a or b):
            raise ValueError(f'{board}: nothing hangs at {at}')
        if place is not None:
            split = min(split, place)
        parts[at] = f'<defs>{defs}</defs>{a or b}'
    snow = r'<circle [^>]*class="mv (?:snow|afall)"[^>]*></circle>|<circle class="mv (?:snow|afall)"[^>]*></circle>'
    return f'<defs>{defs}</defs>', re.sub(snow, '', scene), re.sub(snow, '', over), parts, split


def wait_for(png):
    """Headless Chrome sometimes writes the picture and never exits."""
    for _ in range(100):
        if png.exists() and png.read_bytes()[-8:-4] == b'IEND':
            return
        time.sleep(.1)
    raise TimeoutError(png)


def shot(job):
    """job: (asset, (x, y, w, h), svg body, css background or None)."""
    asset, (x, y, w, h), body, bg = job
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        page = pathlib.Path(tmp, 'page.html')
        page.write_text(
            '<style>body{margin:0;background:%s}.mv{animation:none}</style>'
            '<svg xmlns="http://www.w3.org/2000/svg" style="display:block" '
            'width="%s" height="%s" viewBox="%s %s %s %s" fill="none">%s</svg>'
            % (bg or 'transparent', w, h, x, y, w, h, body)
        )
        png = pathlib.Path(tmp, 'page.png')
        chrome = subprocess.Popen(
            [CHROME, '--headless=new', '--hide-scrollbars',
             f'--force-device-scale-factor={SCALE}',
             '--default-background-color=00000000',
             f'--window-size={max(w, 500)},{h}', f'--screenshot={png}',
             f'--user-data-dir={tmp}/chrome', page.as_uri()],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            wait_for(png)
        finally:
            chrome.kill()
            chrome.wait()
        image = Image.open(png).crop((0, 0, w * SCALE, h * SCALE))
        target = OUT / f'{asset}.webp'
        if bg:
            image.convert('RGB').save(target, quality=86, method=6)
        else:
            image.save(target, quality=86, method=6)
    return f'{target.name}: {w}x{h} {target.stat().st_size // 1024} KB'


def retry(job):
    for _ in range(4):
        try:
            return shot(job)
        except TimeoutError:
            continue
    return shot(job)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    found, jobs = {}, []
    for season, home in HOMES.items():
        defs, scene, over, parts, split = read(home['board'])
        found.update({(home['board'], at): body for at, body in parts.items()})
        sky = re.search(r'<linearGradient id="sky".*?stop-color="(#\w+)"', defs, re.S).group(1)
        frame = (0, -SKY, 390, 300 + SKY)
        if home.get('behind'):
            jobs.append((f'{season}_overview', frame, defs + scene[:split], sky))
            jobs.append((f'{season}_hills', (0, 90, 390, 210), defs + scene[split:], None))
        else:
            jobs.append((f'{season}_overview', frame, defs + scene, sky))
        if home.get('strip'):
            jobs.append((f'{season}_card', (0, 150, 390, 102), defs + over, None))
    fall = r'<g transform="translate\([-\d. ]+\)"><g class="mv fall"'
    for season, load in LOADS.items():
        defs, scene, over, parts, _ = read(load['board'])
        found.update({(load['board'], at): body for at, body in parts.items()})
        jobs.append((f'{season}_loading', (0, 0, 390, 560), defs + scene, None))
        if load.get('top'):
            jobs.append((f'{season}_top', load['top'], defs + take(over, fall)[0], None))
    for asset, (board, at, place, (left, top, right, bottom)) in SPRITES.items():
        x, y = place or map(float, at.split())
        jobs.append((asset, (x + left, y + top, right - left, bottom - top), found[(board, at)], None))
    names = tuple(sys.argv[1:])
    jobs = [job for job in jobs if not names or job[0].startswith(names)]
    with ThreadPoolExecutor(3) as pool:
        for line in pool.map(retry, jobs):
            print(line)


if __name__ == '__main__':
    main()
