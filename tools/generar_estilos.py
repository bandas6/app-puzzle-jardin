"""Genera los estilos de arte alternativos de Brotes (fichas, marco y fondo).
Uso: python3 tools/generar_estilos.py   (desde la carpeta del proyecto)"""
import math, random, os
OUT = 'assets/skins'
GLYPH = {
0:'<g fill="#fff"><circle cx="96" cy="62" r="20"/><circle cx="128" cy="85" r="20"/><circle cx="116" cy="123" r="20"/><circle cx="76" cy="123" r="20"/><circle cx="64" cy="85" r="20"/></g><circle cx="96" cy="96" r="16" fill="#CEN"/>',
1:'<circle cx="96" cy="96" r="28" fill="#fff"/><g stroke="#fff" stroke-width="13" stroke-linecap="round"><path d="M96 38v12M96 142v12M38 96h12M142 96h12M55 55l9 9M128 128l9 9M55 137l9-9M128 64l9-9"/></g>',
2:'<path d="M96 36s-42 48-42 76a42 42 0 0 0 84 0c0-28-42-76-42-76z" fill="#fff"/>',
3:'<path d="M48 146c0-62 36-98 100-100-2 64-38 100-100 100z" fill="#fff"/><path d="M52 142l64-62" stroke="#VEIN" stroke-width="8" stroke-linecap="round"/>',
4:'<g fill="#fff"><circle cx="76" cy="78" r="18"/><circle cx="116" cy="78" r="18"/><circle cx="96" cy="108" r="18"/><circle cx="62" cy="112" r="15"/><circle cx="130" cy="112" r="15"/><circle cx="96" cy="140" r="15"/></g><path d="M96 60V42q14-6 22 2" stroke="#fff" stroke-width="8" fill="none" stroke-linecap="round"/>',
'bomb':'<circle cx="90" cy="108" r="46" fill="#fff"/><path d="M122 70l14-14" stroke="#fff" stroke-width="10" stroke-linecap="round"/><path d="M146 40l5 12 12 5-12 5-5 12-5-12-12-5 12-5z" fill="#fff"/>',
'ray':'<path d="M108 30L56 106h36l-12 58 58-82H100z" fill="#fff"/>',
'weed':'<path d="M60 146q-6-50 14-70M96 146q0-60 6-84M130 146q8-46-12-72M78 146q-24-30-30-56M116 146q26-26 34-52" stroke="#fff" stroke-width="12" fill="none" stroke-linecap="round"/>',
}
NAMES = {0:'tile_0',1:'tile_1',2:'tile_2',3:'tile_3',4:'tile_4','bomb':'tile_bomb','ray':'tile_ray','weed':'tile_weed'}

def svg(w, h, body, defs=''):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{defs}</defs>{body}</svg>'

def glyph(k, fill, cen='#ffd84d', vein=None, stroke=None, sw=0):
    g = GLYPH[k].replace('#CEN', cen).replace('#VEIN', vein or fill)
    g = g.replace('fill="#fff"', f'fill="{fill}"').replace('stroke="#fff"', f'stroke="{fill}"')
    if stroke:  # contorno dibujado a mano: se dibuja el glifo más grueso detrás
        back = GLYPH[k].replace('#CEN', stroke).replace('#VEIN', stroke).replace('fill="#fff"', f'fill="{stroke}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round"').replace('stroke="#fff" stroke-width="13"', f'stroke="{stroke}" stroke-width="{13+sw}"').replace('stroke="#fff" stroke-width="12"', f'stroke="{stroke}" stroke-width="{12+sw}"').replace('stroke="#fff" stroke-width="8"', f'stroke="{stroke}" stroke-width="{8+sw}"').replace('stroke="#fff" stroke-width="10"', f'stroke="{stroke}" stroke-width="{10+sw}"')
        g = back + g
    return g

def write(skin, name, content):
    os.makedirs(f'{OUT}/{skin}', exist_ok=True)
    open(f'{OUT}/{skin}/{name}.svg', 'w').write(content)

# ------------------------------------------------------------------ ACUARELA
def wobble(cx, cy, r, rad, seed, amp=4.0, n=48, e=4.5):
    rnd = random.Random(seed)
    ph = [rnd.uniform(0, 6.28) for _ in range(3)]
    pts = []
    for i in range(n):
        t = i / n * 2 * math.pi
        # cuadrado redondeado (superelipse) con ruido suave
        c, s = math.cos(t), math.sin(t)
        rr = r / ((abs(c) ** e + abs(s) ** e) ** (1 / e))
        rr += amp * (math.sin(3 * t + ph[0]) * .5 + math.sin(5 * t + ph[1]) * .3 + math.sin(7 * t + ph[2]) * .2)
        pts.append((cx + rr * c, cy + rr * s))
    d = 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts) + 'Z'
    return d

def acuarela():
    pal = {0:('#f4a3a8','#c4636b'),1:('#f7d27a','#b8892a'),2:('#9cc7ea','#4f8fc4'),3:('#a8d5a2','#5e9e5a'),4:('#c9b0e4','#8a68b8'),
           'bomb':('#8d8a99','#4a4656'),'ray':('#f7e08a','#b8892a'),'weed':('#d9bd96','#8a6a44')}
    for k, (base, line) in pal.items():
        rnd = random.Random(str(k))
        dots = ''.join(f'<circle cx="{rnd.uniform(30,162):.0f}" cy="{rnd.uniform(30,162):.0f}" r="{rnd.uniform(1,2.4):.1f}" fill="{line}" opacity=".25"/>' for _ in range(14))
        defs = f'<radialGradient id="w" cx=".4" cy=".35" r=".75"><stop offset="0" stop-color="#fffaf0" stop-opacity=".75"/><stop offset=".55" stop-color="{base}" stop-opacity=".2"/><stop offset="1" stop-color="{line}" stop-opacity=".35"/></radialGradient>'
        gfill = '#fffdf7'
        if k == 'weed':
            g = glyph(k, '#7cb36a', stroke='#4d7a40', sw=0)
        else:
            g = glyph(k, gfill, cen=base, vein=line, stroke=line, sw=9)
        body = (f'<path d="{wobble(97,100,80,24,str(k)+"s",3)}" fill="{line}" opacity=".18"/>'
                f'<path d="{wobble(96,96,80,24,str(k),4)}" fill="{base}"/>'
                f'<path d="{wobble(96,96,80,24,str(k),4)}" fill="url(#w)"/>'
                f'<path d="{wobble(94,94,74,24,str(k)+"b",5)}" fill="none" stroke="{line}" stroke-width="3" opacity=".45"/>'
                f'{dots}<g transform="translate(96 98) scale(.86) translate(-96 -96)">{g}</g>')
        write('acuarela', NAMES[k], svg(192, 192, body, defs))
    tape = lambda x, y, r: f'<rect x="{x-22}" y="{y-9}" width="44" height="18" fill="#f3e3b5" opacity=".85" transform="rotate({r} {x} {y})"/>'
    frame = (f'<path d="{wobble(120,122,112,30,"fs",2,64)}" fill="#c9b89c" opacity=".5"/>'
             f'<path d="{wobble(120,116,112,30,"f",2,64)}" fill="#fbf3e4" stroke="#b9a88a" stroke-width="3"/>'
             '<rect x="26" y="24" width="188" height="176" rx="22" fill="#eadcc4"/>'
             + tape(28, 22, -30) + tape(212, 22, 30) + tape(28, 204, 30) + tape(212, 204, -30))
    write('acuarela', 'board_frame', svg(240, 240, frame))
    rnd = random.Random(7)
    blobs = ''
    for c, n in [('#cfe3c6', 6), ('#f6d6c4', 4), ('#d4e6f4', 5), ('#efe0f3', 3)]:
        for _ in range(n):
            x, y, r = rnd.uniform(-60, 780), rnd.uniform(-60, 1340), rnd.uniform(90, 230)
            blobs += f'<path d="{wobble(x,y,r,r*.5,str(x),r*.08,e=2.0)}" fill="{c}" opacity=".55"/>'
    leaves = ''.join(f'<g transform="translate({x} {y}) rotate({a})" fill="none" stroke="#8fb488" stroke-width="3" opacity=".6"><path d="M0 0c20-30 60-30 80 0-20 30-60 30-80 0z"/><path d="M0 0h80"/></g>' for x, y, a in [(40,80,-20),(600,160,200),(30,1140,10),(610,1180,-160),(560,600,240)])
    write('acuarela', 'bg_game', svg(720, 1280, f'<rect width="720" height="1280" fill="#f8f1e5"/>{blobs}{leaves}'))

# ------------------------------------------------------------------ PLANO
def plano():
    pal = {0:('#ff5d5d','#d63c46'),1:('#ffb800','#d98e00'),2:('#3d7bff','#2a5ad1'),3:('#1fbf75','#14935a'),4:('#8f5bff','#6a3be0'),
           'bomb':('#2b3150','#171b30'),'ray':('#2b3150','#171b30'),'weed':('#b88a5a','#8a6036')}
    for k, (base, dark) in pal.items():
        gcol = '#ffd23f' if k in ('bomb', 'ray') else ('#7ad35a' if k == 'weed' else '#ffffff')
        body = (f'<rect x="12" y="20" width="168" height="160" rx="40" fill="{dark}"/>'
                f'<rect x="12" y="10" width="168" height="160" rx="40" fill="{base}"/>'
                f'<g transform="translate(96 92) scale(.82) translate(-96 -96)">{glyph(k, gcol, cen=base, vein=base)}</g>')
        write('plano', NAMES[k], svg(192, 192, body))
    frame = ('<rect x="4" y="14" width="232" height="222" rx="40" fill="#151a33"/>'
             '<rect x="4" y="4" width="232" height="222" rx="40" fill="#22284a"/>'
             '<rect x="26" y="24" width="188" height="176" rx="24" fill="#2d3560"/>')
    write('plano', 'board_frame', svg(240, 240, frame))
    shapes = ('<circle cx="640" cy="120" r="170" fill="#ffd9cf"/><circle cx="60" cy="420" r="120" fill="#d6e4ff"/>'
              '<rect x="520" y="980" width="320" height="320" rx="80" fill="#cdeedc" transform="rotate(20 680 1140)"/>'
              '<circle cx="90" cy="1180" r="150" fill="#ffe9b3"/>'
              + ''.join(f'<rect x="{x}" y="{y}" width="18" height="18" rx="5" fill="{c}" transform="rotate({a} {x+9} {y+9})"/>' for x, y, c, a in
                        [(120,160,'#ff5d5d',20),(300,90,'#ffb800',-15),(560,420,'#3d7bff',35),(80,760,'#1fbf75',10),(660,820,'#8f5bff',-25),(380,1220,'#ff5d5d',40)]))
    write('plano', 'bg_game', svg(720, 1280, f'<rect width="720" height="1280" fill="#f3f0ea"/>{shapes}'))

# ------------------------------------------------------------------ PIXEL
def runs(grid, colors, px, ox=0, oy=0):
    out = []
    for y, row in enumerate(grid):
        x = 0
        while x < len(row):
            c = row[x]
            if c in colors:
                x2 = x
                while x2 + 1 < len(row) and row[x2 + 1] == c:
                    x2 += 1
                out.append(f'<rect x="{ox+x*px}" y="{oy+y*px}" width="{(x2-x+1)*px}" height="{px}" fill="{colors[c]}"/>')
                x = x2 + 1
            else:
                x += 1
    return ''.join(out)

def pix_glyph(k):
    G = [['.'] * 12 for _ in range(12)]
    def put(fn, ch):
        for y in range(12):
            for x in range(12):
                if fn(x + .5, y + .5):
                    G[y][x] = ch
    d = lambda x, y, cx, cy: math.hypot(x - cx, y - cy)
    if k == 0:
        for a in range(5):
            t = a * 2 * math.pi / 5 - math.pi / 2
            cx, cy = 6 + 3.3 * math.cos(t), 6.3 + 3.3 * math.sin(t)
            put(lambda x, y, cx=cx, cy=cy: d(x, y, cx, cy) < 1.9, 'w')
        put(lambda x, y: d(x, y, 6, 6.3) < 1.8, 'y')
    elif k == 1:
        put(lambda x, y: d(x, y, 6, 6) < 2.7, 'w')
        for a in range(8):
            t = a * math.pi / 4
            put(lambda x, y, t=t: 3.9 < d(x, y, 6, 6) < 6.2 and abs((x - 6) * math.sin(t) - (y - 6) * math.cos(t)) < .95 and ((x - 6) * math.cos(t) + (y - 6) * math.sin(t)) > 0, 'w')
    elif k == 2:
        put(lambda x, y: d(x, y, 6, 7.6) < 3.6 or (1 < y < 7.6 and abs(x - 6) < (y - 1) * .55), 'w')
        put(lambda x, y: d(x, y, 4.6, 8.4) < .9, 'l')
    elif k == 3:
        put(lambda x, y: d(x, y, 1.5, 10.5) < 9 and d(x, y, 10.5, 1.5) < 9, 'w')
        put(lambda x, y: abs(x + y - 12) < .8 and 2 < x < 10, 'l')
    elif k == 4:
        for cx, cy in [(4.3,4.8),(7.7,4.8),(6,7.4),(3,8),(9,8),(6,10)]:
            put(lambda x, y, cx=cx, cy=cy: d(x, y, cx, cy) < 1.7, 'w')
        put(lambda x, y: abs(x - 6) < .6 and 1 < y < 3.4, 'w')
    elif k == 'bomb':
        put(lambda x, y: d(x, y, 5.5, 7) < 4.3, 'k')
        put(lambda x, y: d(x, y, 4, 5.5) < 1.1, 'w')
        put(lambda x, y: abs((x - 9) + (y - 2.5)) < .8 and 8 < x < 10.5, 'y')
    elif k == 'ray':
        poly = [(7,0.5),(2.5,7),(5.6,7),(4.4,11.5),(9.6,4.8),(6.4,4.8)]
        def inside(x, y):
            c = False
            for i in range(len(poly)):
                (x1, y1), (x2, y2) = poly[i], poly[i - 1]
                if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
                    c = not c
            return c
        put(inside, 'y')
    elif k == 'weed':
        for bx in (3, 6, 9):
            put(lambda x, y, bx=bx: abs(x - bx - (11 - y) * .15) < .7 and y > 3, 'g')
            put(lambda x, y, bx=bx: d(x, y, bx + 1.2, 4) < 1.2, 'g')
    # sombra de 1 píxel abajo a la derecha (estilo pixel clásico)
    O = [r[:] for r in G]
    for y in range(12):
        for x in range(12):
            if G[y][x] == '.' and y > 0 and x > 0 and G[y - 1][x - 1] not in '.lo':
                O[y][x] = 'o'
    return O

def pixel():
    pal = {0:('#e8464f','#ff8a8f','#a8243a'),1:('#f2a516','#ffd35c','#b06a00'),2:('#2f7de1','#7cb7ff','#1a4c9c'),3:('#2fa04a','#7fd77a','#1a6a2e'),4:('#8e48cc','#c69af0','#5a2690'),
           'bomb':('#4a4f5c','#7d8494','#262a33'),'ray':('#4a4f5c','#7d8494','#262a33'),'weed':('#a8763f','#d9a56a','#6a4422')}
    for k, (base, light, dark) in pal.items():
        T = []
        for y in range(16):
            row = ''
            for x in range(16):
                corner = (x in (0, 15) and y in (0, 1, 14, 15)) or (y in (0, 15) and x in (0, 1, 14, 15))
                if corner: row += '.'
                elif x in (0, 15) or y in (0, 15): row += 'O'
                elif y == 1 or x == 1: row += 'L'
                elif y == 14 or x == 14: row += 'D'
                else: row += 'B'
            T.append(row)
        G = pix_glyph(k)
        T = [list(r) for r in T]
        for y in range(12):
            for x in range(12):
                if G[y][x] != '.':
                    T[y + 2][x + 2] = G[y][x]
        cols = {'O': '#1b1420', 'L': light, 'D': dark, 'B': base, 'w': '#ffffff', 'y': '#ffd84d', 'k': '#1b1b22',
                'o': dark, 'l': light, 'g': '#5cc04a'}
        write('pixel', NAMES[k], svg(192, 192, f'<g shape-rendering="crispEdges">{runs(T, cols, 12)}</g>'))
    # marco de madera pixel (20x20 celdas de 12 px)
    F = []
    for y in range(20):
        row = ''
        for x in range(20):
            corner = (x in (0, 19) and y in (0, 18, 19)) or (y in (0, 19) and x in (0, 19))
            if y == 19: row += '.' if x in (0, 19) else 'S'
            elif corner: row += '.'
            elif x in (0, 19) or y in (0, 18): row += 'O'
            elif 2 <= x <= 17 and 2 <= y <= 16: row += 'I'
            elif y == 1: row += 'L'
            else: row += 'W' if (x + y) % 5 else 'w'
        F.append(row)
    write('pixel', 'board_frame', svg(240, 240, f'<g shape-rendering="crispEdges">{runs(F, {"O":"#1b1420","L":"#e0a868","W":"#b9783e","w":"#9c6331","I":"#5a3a22","S":"#00000055"}, 12)}</g>'))
    # fondo pixel: cielo en franjas, nubes, colinas y pasto (60x107 celdas)
    W, H = 60, 107
    sky = ['#7ec8f5', '#94d3f7', '#acdcf8', '#c4e6fa', '#dcf0fb']
    B = []
    rnd = random.Random(3)
    for y in range(H):
        row = []
        for x in range(W):
            if y < 50:
                band = min(4, y // 10)
                c = 's%d' % band
                if y % 10 == 9 and x % 2 == 0 and band < 4: c = 's%d' % (band + 1)
            else:
                h1 = 50 + 4 * math.sin(x / 7.0) + 2 * math.sin(x / 3.1)
                c = 'h' if y < h1 + 6 else 'g'
                if y < h1: c = 's4'
                if c == 'g' and rnd.random() < .04: c = 'G'
            row.append(c)
        B.append(row)
    for cx, cy, w in [(10, 10, 9), (42, 18, 11), (28, 34, 7)]:
        for y in range(cy, cy + 3):
            for x in range(cx - (y - cy), cx + w + (y - cy)):
                if 0 <= x < W: B[y][x] = 'c'
    cols = {'s%d' % i: sky[i] for i in range(5)}
    cols.update({'h': '#79bb63', 'g': '#5aa848', 'G': '#7fcf62', 'c': '#ffffff'})
    write('pixel', 'bg_game', svg(720, 1284, f'<g shape-rendering="crispEdges">{runs(B, cols, 12)}</g>'))

# ------------------------------------------------------------------ NOCHE
def noche():
    pal = {0:'#ff6b8a',1:'#ffd166',2:'#5ec8ff',3:'#6ee7a0',4:'#c49bff','bomb':'#ff9f43','ray':'#ffe066','weed':'#9bd46a'}
    for k, c in pal.items():
        defs = f'<radialGradient id="g" cx=".5" cy=".5" r=".6"><stop offset="0" stop-color="{c}" stop-opacity=".45"/><stop offset="1" stop-color="{c}" stop-opacity="0"/></radialGradient>'
        halo = glyph(k, c).replace('<g fill', '<g opacity=".25" fill')
        body = (f'<rect x="10" y="14" width="172" height="170" rx="44" fill="#070a18"/>'
                f'<rect x="10" y="8" width="172" height="170" rx="44" fill="#1b2140"/>'
                f'<rect x="10" y="8" width="172" height="170" rx="44" fill="url(#g)"/>'
                f'<rect x="12" y="10" width="168" height="166" rx="42" fill="none" stroke="{c}" stroke-width="4" opacity=".8"/>'
                f'<g transform="translate(96 93) scale(.98) translate(-96 -96)" opacity=".35">{glyph(k, c, cen=c, vein=c, stroke=c, sw=18)}</g>'
                f'<g transform="translate(96 93) scale(.84) translate(-96 -96)">{glyph(k, "#ffffff", cen=c, vein=c, stroke=c, sw=6)}</g>')
        write('noche', NAMES[k], svg(192, 192, body, defs))
    lamp = lambda x, y: f'<circle cx="{x}" cy="{y}" r="16" fill="#ffd36b" opacity=".25"/><circle cx="{x}" cy="{y}" r="7" fill="#ffe9a8"/>'
    frame = ('<rect x="4" y="12" width="232" height="226" rx="46" fill="#05070f"/>'
             '<rect x="4" y="4" width="232" height="222" rx="46" fill="#3a2a22"/>'
             '<path d="M30 14q90-6 180 0" stroke="#5a4232" stroke-width="4" fill="none"/>'
             '<rect x="26" y="24" width="188" height="176" rx="28" fill="#10142a"/>'
             + lamp(20, 18) + lamp(220, 18) + lamp(20, 208) + lamp(220, 208))
    write('noche', 'board_frame', svg(240, 240, frame))
    rnd = random.Random(11)
    stars = ''.join(f'<circle cx="{rnd.uniform(0,720):.0f}" cy="{rnd.uniform(0,640):.0f}" r="{rnd.uniform(1,2.6):.1f}" fill="#fff" opacity="{rnd.uniform(.4,1):.2f}"/>' for _ in range(70))
    flies = ''.join(f'<circle cx="{x}" cy="{y}" r="14" fill="#ffe066" opacity=".18"/><circle cx="{x}" cy="{y}" r="4" fill="#fff4b0"/>' for x, y in [(80,820),(640,760),(560,1060),(150,1160),(360,980),(690,1200),(40,980)])
    defs = '<linearGradient id="n" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0b1028"/><stop offset=".6" stop-color="#1d2b55"/><stop offset="1" stop-color="#14263a"/></linearGradient>'
    body = (f'<rect width="720" height="1280" fill="url(#n)"/>{stars}'
            '<circle cx="580" cy="150" r="70" fill="#fff6d6" opacity=".12"/><circle cx="580" cy="150" r="44" fill="#f4efd6"/><circle cx="600" cy="138" r="40" fill="#0f1530" opacity=".9"/>'
            '<path d="M0 700q140-90 300-30t420-20V1280H0z" fill="#16233f"/><path d="M0 800q200-60 400 0t320-10V1280H0z" fill="#112033"/>'
            f'{flies}')
    write('noche', 'bg_game', svg(720, 1280, body, defs))

if __name__ == '__main__':
    acuarela(); plano(); pixel(); noche(); print('estilos generados')
