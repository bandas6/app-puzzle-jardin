"""Genera tile_stone.svg (piedra) y tile_stone_cracked.svg (piedra rajada) para cada estilo.
Uso: python3 tools/generar_piedras.py"""
import math, os, random

ROOT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'skins')
CRACK = 'M96 40l-10 30 16 14-14 26 10 18M102 84l26-8 10 16M86 70l-30 8-8 18M88 110l-26 18'


def svg(body, defs=''):
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="192" height="192" viewBox="0 0 192 192">'
            f'<defs>{defs}</defs>{body}</svg>')


def rock_path(cx=96, cy=104, rx=74, ry=62, seed=3, amp=6, n=14):
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = i / n * math.tau
        r = 1 + rnd.uniform(-amp, amp) / 100
        pts.append((cx + math.cos(a) * rx * r, cy + math.sin(a) * ry * r * (1.08 if math.sin(a) > 0 else 1)))
    d = ''
    for i, p in enumerate(pts):
        q = pts[(i + 1) % n]
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        d += (f'M{m[0]:.1f} {m[1]:.1f}' if i == 0 else '') + f'Q{q[0]:.1f} {q[1]:.1f} {((q[0] + pts[(i + 2) % n][0]) / 2):.1f} {((q[1] + pts[(i + 2) % n][1]) / 2):.1f}'
    return d + 'Z'


def caramelo(cracked):
    d = rock_path()
    defs = ('<linearGradient id="r" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c9ccd6"/>'
            '<stop offset=".6" stop-color="#8f95a3"/><stop offset="1" stop-color="#5d6371"/></linearGradient>'
            '<radialGradient id="h" cx=".35" cy=".25" r=".6"><stop offset="0" stop-color="#fff" stop-opacity=".7"/>'
            '<stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>')
    b = (f'<ellipse cx="96" cy="170" rx="70" ry="12" fill="rgba(40,30,20,.28)"/>'
         f'<path d="{d}" fill="#4a4f5c" transform="translate(0 8)"/><path d="{d}" fill="url(#r)"/><path d="{d}" fill="url(#h)"/>'
         '<ellipse cx="66" cy="74" rx="16" ry="9" fill="#fff" opacity=".55" transform="rotate(-25 66 74)"/>'
         '<circle cx="128" cy="124" r="6" fill="#5d6371" opacity=".5"/><circle cx="108" cy="140" r="4" fill="#5d6371" opacity=".5"/>')
    if cracked:
        b += f'<path d="{CRACK}" stroke="#2e323c" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    return svg(b, defs)


def acuarela(cracked):
    d = rock_path(seed=5, amp=9, n=18)
    b = (f'<path d="{d}" fill="#b9bccb" opacity=".9" transform="translate(3 6)"/>'
         f'<path d="{d}" fill="#cfd2de" stroke="#8d90a3" stroke-width="5" stroke-linejoin="round"/>'
         '<path d="M50 90q20-30 50-34" stroke="#fff" stroke-width="10" fill="none" stroke-linecap="round" opacity=".7"/>'
         '<circle cx="124" cy="128" r="9" fill="#b0b3c4"/><circle cx="76" cy="134" r="6" fill="#b0b3c4"/>')
    if cracked:
        b += f'<path d="{CRACK}" stroke="#6d7085" stroke-width="5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    return svg(b)


def plano(cracked):
    b = ('<path d="M44 150L30 104 52 56 100 38 146 54 166 100 150 150Z" fill="#7d849c"/>'
         '<path d="M52 56l48-18 46 16-20 40-44 4z" fill="#a4abc0"/>'
         '<path d="M126 94l40 6-16 50-34-10z" fill="#636a82"/>')
    if cracked:
        b += f'<path d="{CRACK}" stroke="#22284a" stroke-width="7" fill="none" stroke-linejoin="miter"/>'
    return svg(b)


def pixel(cracked):
    # piedra en una rejilla de 16x16 (12 px por celda)
    rows = ['................', '................', '.....######.....', '...##oooooo##...',
            '..#oo++oooooo#..', '.#oo++oooooooo#.', '.#o+ooooooooxo#.', '#ooooooooooooxx#',
            '#oooooooooooxxx#', '#ooooooooooxxxx#', '#oooooooooxxxxx#', '.#ooooooxxxxxx#.',
            '.##xxxxxxxxxxx#.', '...##########...', '................', '................']
    if cracked:
        for (r, c) in [(4, 8), (5, 8), (6, 7), (7, 7), (7, 8), (8, 9), (9, 9), (10, 8), (11, 8), (8, 5), (8, 4), (9, 3)]:
            row = list(rows[r]); row[c] = '#'; rows[r] = ''.join(row)
    col = {'#': '#1b1420', 'o': '#8c8fa3', '+': '#c9cbd8', 'x': '#5e6175'}
    b = ''.join(f'<rect x="{c*12}" y="{r*12}" width="12" height="12" fill="{col[ch]}"/>'
                for r, line in enumerate(rows) for c, ch in enumerate(line) if ch in col)
    return svg(f'<g shape-rendering="crispEdges">{b}</g>')


def noche(cracked):
    d = rock_path(seed=7)
    b = (f'<path d="{d}" fill="none" stroke="#7d8ad6" stroke-width="14" opacity=".25"/>'
         f'<path d="{d}" fill="#3b4470" stroke="#9aa6ff" stroke-width="4"/>'
         '<path d="M58 84q18-24 44-28" stroke="#c6ccff" stroke-width="7" fill="none" stroke-linecap="round" opacity=".7"/>'
         '<circle cx="126" cy="126" r="6" fill="#2a3158"/><circle cx="82" cy="136" r="4" fill="#2a3158"/>')
    if cracked:
        b += f'<path d="{CRACK}" stroke="#ffd166" stroke-width="5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    return svg(b)


for name, fn in [('caramelo', caramelo), ('acuarela', acuarela), ('plano', plano), ('pixel', pixel), ('noche', noche)]:
    for cracked in (False, True):
        fname = 'tile_stone_cracked.svg' if cracked else 'tile_stone.svg'
        with open(os.path.join(ROOT, name, fname), 'w') as f:
            f.write(fn(cracked))
print('ok')
