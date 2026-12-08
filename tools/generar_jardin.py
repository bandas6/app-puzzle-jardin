"""Genera los fondos y las decoraciones de las zonas 2 (El estanque) y 3 (El huerto).
Uso: python3 tools/generar_jardin.py   (escribe en assets/garden/)"""
import os

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'garden')
SHADOW = '#1f4a1c'


def svg(w, h, body, defs=''):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<defs>{defs}</defs>{body}</svg>')


def grad(id_, a, b, vertical=True):
    xy = 'x1="0" y1="0" x2="0" y2="1"' if vertical else 'x1="0" y1="0" x2="1" y2="0"'
    return f'<linearGradient id="{id_}" {xy}><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'


def shadow(cx, cy, rx, ry=9):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{SHADOW}" opacity=".28"/>'


def cloud(cx, cy, s):
    return (f'<g fill="#fff" opacity=".9"><ellipse cx="{cx}" cy="{cy}" rx="{70*s}" ry="{26*s}"/>'
            f'<ellipse cx="{cx+30*s}" cy="{cy-15*s}" rx="{42*s}" ry="{29*s}"/><ellipse cx="{cx-28*s}" cy="{cy-7*s}" rx="{31*s}" ry="{22*s}"/></g>')


def sky_and_hills(far='#a6d98e', sun=True):
    b = '<rect width="720" height="560" fill="url(#sky)"/>'
    if sun:
        b += '<circle cx="110" cy="70" r="80" fill="url(#glow)"/><circle cx="110" cy="70" r="34" fill="#ffd86b"/>'
    b += cloud(330, 70, 1) + cloud(560, 110, .8) + cloud(690, 50, .6)
    b += f'<path d="M0 240q120-70 260-26t250-14 210 6V300H0z" fill="{far}"/>'
    for x, y, r, c in [(40, 232, 28, '#6fae63'), (120, 238, 22, '#7cbb6d'), (520, 236, 26, '#6fae63'), (600, 230, 32, '#69a75c'), (680, 236, 24, '#7cbb6d')]:
        b += f'<rect x="{x-5}" y="{y+6}" width="10" height="30" fill="#5d8a52"/><circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
    return b


BG_DEFS = (grad('sky', '#8fd3ff', '#e3f6ff') + grad('grass', '#8fd06c', '#5aa848') +
           '<radialGradient id="glow"><stop offset="0" stop-color="#fff6c8"/><stop offset="1" stop-color="#fff6c8" stop-opacity="0"/></radialGradient>')


def bg_estanque():
    defs = BG_DEFS + grad('water', '#7fd0f0', '#3f9fd0') + '<radialGradient id="shine" cx=".4" cy=".35" r=".6"><stop offset="0" stop-color="#fff" stop-opacity=".45"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
    b = sky_and_hills()
    b += '<rect y="270" width="720" height="290" fill="url(#grass)"/>'
    b += '<path d="M0 272q360-14 720 0" stroke="#bfe6a3" stroke-width="5" fill="none" opacity=".7"/>'
    # estanque
    pond = 'M120 380q10-60 120-70t210-4 170 50-30 110-200 120-250-6-30-90z'
    b += f'<path d="{pond}" fill="#4f8f3e" transform="translate(0 8)"/>'
    b += f'<path d="{pond}" fill="#c9b48a"/>'
    b += '<path d="M134 384q12-52 112-60t200-4 160 46-28 98-190 108-236-6-28-82z" fill="url(#water)"/>'
    b += '<path d="M134 384q12-52 112-60t200-4 160 46-28 98-190 108-236-6-28-82z" fill="url(#shine)"/>'
    for x, y, w in [(250, 360, 60), (420, 420, 80), (330, 470, 50), (520, 380, 40)]:
        b += f'<path d="M{x} {y}h{w}" stroke="#d6f3ff" stroke-width="4" stroke-linecap="round" opacity=".7"/>'
    # piedras del borde
    for x, y, rx in [(140, 400, 18), (610, 372, 16), (230, 490, 14), (560, 470, 20), (430, 318, 12)]:
        b += f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{rx*0.7:.1f}" fill="#a9aeb8"/><ellipse cx="{x-3}" cy="{y-3}" rx="{rx*0.6:.1f}" ry="{rx*0.35:.1f}" fill="#cfd3da"/>'
    # pasto
    for x in range(20, 720, 46):
        y = 300 + (x * 37) % 230
        if not (120 < x < 640 and 320 < y < 500):
            b += f'<path d="M{x} {y}l-4-12M{x} {y}l4-12" stroke="#4f9a3f" stroke-width="3" stroke-linecap="round"/>'
    return svg(720, 560, b, defs)


def bg_huerto():
    defs = BG_DEFS + grad('soil', '#9a6a40', '#6e4526')
    b = sky_and_hills(far='#b5dd8f')
    b += '<rect y="270" width="720" height="290" fill="url(#grass)"/>'
    b += '<path d="M0 272q360-14 720 0" stroke="#bfe6a3" stroke-width="5" fill="none" opacity=".7"/>'
    # surcos en perspectiva
    rows = [(320, 30), (370, 36), (428, 42), (494, 48)]
    for y, h in rows:
        b += f'<path d="M60 {y}h600l30 {h}H30z" fill="#5a3a20" opacity=".35" transform="translate(0 5)"/>'
        b += f'<path d="M60 {y}h600l30 {h}H30z" fill="url(#soil)"/>'
        b += f'<path d="M64 {y+4}h592" stroke="#b78757" stroke-width="3" opacity=".7"/>'
        for x in range(90, 660, 56):
            b += (f'<path d="M{x} {y+h*0.55}q-10-14-2-24q8 6 2 24zM{x} {y+h*0.55}q10-14 2-24q-8 6-2 24z" fill="#5fb548"/>')
    return svg(720, 560, b, defs)


# ---------------- decoraciones del estanque ----------------

def d_puente():
    defs = grad('wd', '#c98a4e', '#93592a')
    b = shadow(130, 100, 120, 8)
    b += '<path d="M10 92q120-90 240 0" stroke="#6a4426" stroke-width="18" fill="none" stroke-linecap="round"/>'
    b += '<path d="M10 86q120-90 240 0" stroke="url(#wd)" stroke-width="16" fill="none" stroke-linecap="round"/>'
    for i in range(9):
        x = 26 + i * 26
        y = 86 - (1 - ((x - 130) / 120) ** 2) * 66
        b += f'<rect x="{x-3}" y="{y-34:.1f}" width="6" height="34" rx="2" fill="#7a4c26"/>'
    b += '<path d="M14 52q116-86 232 0" stroke="#e6b07a" stroke-width="7" fill="none" stroke-linecap="round"/>'
    b += '<path d="M14 50q116-86 232 0" stroke="#a8693a" stroke-width="4" fill="none" stroke-linecap="round"/>'
    return svg(260, 110, b, defs)


def d_nenufares():
    b = ''
    for x, y, r in [(40, 40, 30), (110, 30, 24), (170, 46, 28)]:
        b += f'<path d="M{x} {y}m{-r} 0a{r} {r*0.55} 0 1 0 {2*r} 0l{-r} 0z" fill="#3f9a3f"/>'
        b += f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r*0.55}" fill="#5cc25a"/><path d="M{x} {y}l{r*0.9:.1f} {-r*0.2:.1f}" stroke="#3f9a3f" stroke-width="3"/>'
    for x, y in [(44, 30), (172, 36)]:
        for a in range(0, 360, 60):
            b += f'<ellipse cx="{x}" cy="{y-8}" rx="6" ry="14" fill="#ff9ec4" transform="rotate({a} {x} {y})"/>'
        b += f'<circle cx="{x}" cy="{y}" r="6" fill="#ffd84d"/>'
    return svg(210, 80, b)


def duck(x, y, s, flip=False):
    t = f'translate({x} {y}) scale({-s if flip else s} {s})'
    return (f'<g transform="{t}"><ellipse cx="0" cy="22" rx="34" ry="8" fill="#3f9fd0" opacity=".5"/>'
            '<path d="M-30 6q0 18 30 18t30-14q-6-12-22-10-8-16-20-4-12 2-18 10z" fill="#fffdf3" stroke="#d8cfae" stroke-width="2"/>'
            '<circle cx="14" cy="-8" r="12" fill="#fffdf3" stroke="#d8cfae" stroke-width="2"/>'
            '<path d="M24 -8l14 3-14 4z" fill="#ff9f1c"/><circle cx="17" cy="-11" r="2.5" fill="#2b2b2b"/>'
            '<path d="M-14 6q10 10 26 0" stroke="#e6dfc4" stroke-width="3" fill="none"/></g>')


def d_patos():
    return svg(170, 90, duck(50, 50, 1.0) + duck(125, 58, 0.75))


def d_sauce():
    defs = grad('tr', '#8a5a34', '#5a3a20') + grad('lf', '#a8dc78', '#5aa848')
    b = shadow(130, 290, 100, 10)
    b += '<path d="M118 290q6-80-6-150h28q-10 70-2 150z" fill="url(#tr)"/>'
    b += '<path d="M126 160q-30-20-50-10M134 150q30-24 56-12" stroke="#6a4426" stroke-width="10" fill="none" stroke-linecap="round"/>'
    b += '<ellipse cx="130" cy="110" rx="110" ry="80" fill="url(#lf)"/>'
    for i in range(16):
        x = 30 + i * 13
        h = 120 + (i * 53) % 60
        b += f'<path d="M{x} {70 + (i*17)%30}q{-4 if i%2 else 4} {h/2} 0 {h}" stroke="{["#6fbf55","#8fd06c","#5aa848"][i%3]}" stroke-width="10" fill="none" stroke-linecap="round"/>'
    b += '<ellipse cx="100" cy="80" rx="50" ry="22" fill="#c7ec9c" opacity=".6"/>'
    return svg(260, 300, b, defs)


def d_juncos():
    b = shadow(55, 145, 45, 7)
    for i, (x, h) in enumerate([(25, 110), (45, 130), (62, 100), (80, 125), (95, 90)]):
        b += f'<path d="M{x} 145q{4 if i%2 else -4} {-h/2} 0 {-h}" stroke="#5aa848" stroke-width="5" fill="none" stroke-linecap="round"/>'
        if i % 2 == 0 or i == 3:
            b += f'<rect x="{x-6}" y="{145-h-4}" width="12" height="30" rx="6" fill="#8a5428"/>'
    b += '<path d="M20 145q-10-40-16-60M100 145q14-30 10-58" stroke="#7cc04f" stroke-width="5" fill="none" stroke-linecap="round"/>'
    return svg(115, 155, b)


def d_muelle():
    defs = grad('wd', '#c98a4e', '#93592a')
    b = '<ellipse cx="100" cy="74" rx="96" ry="7" fill="#2f7fb0" opacity=".35"/>'
    for x in (24, 92, 160):
        b += f'<rect x="{x}" y="36" width="12" height="38" rx="3" fill="#5a3a20"/>'
    b += '<path d="M6 30h188l-8 14H14z" fill="#8a5428"/>'
    for i in range(7):
        b += f'<rect x="{8 + i*26}" y="20" width="24" height="14" rx="3" fill="url(#wd)"/>'
    b += '<rect x="156" y="6" width="10" height="26" rx="3" fill="#6a4426"/><path d="M160 10q20 10 8 30" stroke="#d9c49d" stroke-width="4" fill="none"/>'
    return svg(200, 82, b, defs)


def d_rana():
    b = '<ellipse cx="48" cy="58" rx="40" ry="14" fill="#a9aeb8"/><ellipse cx="44" cy="54" rx="28" ry="8" fill="#cfd3da"/>'
    b += '<ellipse cx="48" cy="40" rx="26" ry="18" fill="#5cc25a"/><ellipse cx="48" cy="46" rx="16" ry="10" fill="#bfeaa0"/>'
    b += '<circle cx="34" cy="24" r="9" fill="#5cc25a"/><circle cx="62" cy="24" r="9" fill="#5cc25a"/>'
    b += '<circle cx="34" cy="23" r="5" fill="#fff"/><circle cx="62" cy="23" r="5" fill="#fff"/><circle cx="35" cy="24" r="2.5" fill="#222"/><circle cx="61" cy="24" r="2.5" fill="#222"/>'
    b += '<path d="M38 36q10 6 20 0" stroke="#2f7a2f" stroke-width="2.5" fill="none" stroke-linecap="round"/>'
    b += '<path d="M24 50q-10 2-12 8M72 50q10 2 12 8" stroke="#3f9a3f" stroke-width="6" stroke-linecap="round"/>'
    return svg(96, 74, b)


def d_pajarera():
    defs = grad('wd', '#ffb35c', '#e07a2e')
    b = shadow(45, 200, 26, 6)
    b += '<rect x="40" y="80" width="10" height="120" fill="#6a4426"/>'
    b += '<rect x="18" y="40" width="54" height="50" rx="4" fill="url(#wd)"/>'
    b += '<path d="M10 44l35-30 35 30z" fill="#d64545"/><path d="M10 44l35-30 35 30" stroke="#a83232" stroke-width="5" fill="none" stroke-linejoin="round"/>'
    b += '<circle cx="45" cy="62" r="9" fill="#5a3a20"/><rect x="42" y="74" width="6" height="10" fill="#6a4426"/>'
    b += '<g transform="translate(64 34)"><ellipse cx="0" cy="0" rx="10" ry="8" fill="#5ab0ff"/><circle cx="7" cy="-5" r="6" fill="#5ab0ff"/><path d="M12 -5l6 2-6 2z" fill="#ffb000"/><circle cx="9" cy="-6" r="1.5" fill="#222"/></g>'
    return svg(90, 210, b, defs)


# ---------------- decoraciones del huerto ----------------

def d_cobertizo():
    defs = grad('wl', '#e0a46a', '#b0703e') + grad('rf', '#d65a4a', '#a83a32')
    b = shadow(115, 204, 105, 9)
    b += '<rect x="22" y="80" width="186" height="124" fill="url(#wl)"/>'
    for x in range(30, 208, 18):
        b += f'<path d="M{x} 84v118" stroke="#a3653a" stroke-width="2" opacity=".6"/>'
    b += '<path d="M6 88l109-74 109 74z" fill="url(#rf)"/><path d="M6 88l109-74 109 74" stroke="#7d2b25" stroke-width="7" fill="none" stroke-linejoin="round"/>'
    b += '<rect x="86" y="120" width="58" height="84" rx="4" fill="#7a4a26"/><path d="M90 124l50 76M140 124l-50 76" stroke="#5a3a20" stroke-width="5"/>'
    b += '<rect x="38" y="104" width="34" height="30" rx="3" fill="#bfe8ff" stroke="#fff" stroke-width="5"/><rect x="158" y="104" width="34" height="30" rx="3" fill="#bfe8ff" stroke="#fff" stroke-width="5"/>'
    b += '<circle cx="115" cy="58" r="10" fill="#bfe8ff" stroke="#fff" stroke-width="4"/>'
    return svg(230, 214, b, defs)


def d_espantapajaros():
    b = shadow(65, 214, 34, 6)
    b += '<rect x="60" y="60" width="10" height="154" fill="#6a4426"/><rect x="8" y="78" width="114" height="10" fill="#6a4426"/>'
    b += '<path d="M36 76h58l8 70H28z" fill="#4a7fd6"/><path d="M36 76h58l8 70H28z" fill="none" stroke="#335fa8" stroke-width="3"/>'
    b += '<rect x="44" y="96" width="14" height="14" fill="#e85a5a"/><rect x="74" y="116" width="14" height="12" fill="#ffd166"/>'
    b += '<path d="M8 80l-6 14M8 86l-8 4M122 80l6 14M122 86l8 4" stroke="#e6c25c" stroke-width="4" stroke-linecap="round"/>'
    b += '<circle cx="65" cy="50" r="22" fill="#f2d7a6"/><circle cx="57" cy="48" r="3" fill="#333"/><circle cx="73" cy="48" r="3" fill="#333"/>'
    b += '<path d="M55 58q10 7 20 0" stroke="#333" stroke-width="3" fill="none" stroke-linecap="round"/>'
    b += '<path d="M26 34h78l-12-6q-6-24-27-24t-27 24z" fill="#c98a4e"/><rect x="40" y="22" width="50" height="6" fill="#e85a5a"/>'
    return svg(130, 222, b)


def d_girasoles():
    b = shadow(80, 200, 66, 7)
    for x, h, s in [(40, 120, .8), (82, 160, 1.0), (124, 110, .75)]:
        top = 200 - h
        b += f'<path d="M{x} 200q-4-{h/2} 0-{h}" stroke="#4f9a3f" stroke-width="7" fill="none"/>'
        b += f'<path d="M{x} {200-h*0.45}q-24-8-30 6 18 8 30-6zM{x} {200-h*0.3}q24-8 30 6-18 8-30-6z" fill="#5fb548"/>'
        for a in range(0, 360, 30):
            b += f'<ellipse cx="{x}" cy="{top-18*s:.1f}" rx="{8*s:.1f}" ry="{18*s:.1f}" fill="#ffc233" transform="rotate({a} {x} {top})"/>'
        b += f'<circle cx="{x}" cy="{top}" r="{16*s:.1f}" fill="#7a4a26"/><circle cx="{x-4*s:.1f}" cy="{top-4*s:.1f}" r="{5*s:.1f}" fill="#9a6a40"/>'
    return svg(165, 210, b)


def d_calabazas():
    defs = grad('pk', '#ffab4a', '#e0702a')
    b = shadow(88, 86, 80, 8)
    for x, y, s in [(52, 56, 1.0), (124, 64, .8)]:
        b += f'<g transform="translate({x} {y}) scale({s})">'
        for dx in (-22, 22, 0):
            b += f'<ellipse cx="{dx}" cy="0" rx="{26 if dx else 22}" ry="28" fill="url(#pk)" stroke="#c45a1e" stroke-width="2"/>'
        b += '<path d="M0 -26q2-14 10-16" stroke="#4f9a3f" stroke-width="7" fill="none" stroke-linecap="round"/>'
        b += '<path d="M8 -30q16-10 22 2" stroke="#5fb548" stroke-width="4" fill="none"/><ellipse cx="-14" cy="-10" rx="8" ry="4" fill="#fff" opacity=".35"/></g>'
    return svg(175, 96, b, defs)


def d_carretilla():
    defs = grad('mt', '#7ec2e8', '#3f86b8')
    b = shadow(84, 96, 74, 7)
    b += '<path d="M30 30h110l-14 42H44z" fill="url(#mt)" stroke="#2f6a93" stroke-width="4" stroke-linejoin="round"/>'
    b += '<path d="M44 72l-8 22M126 72l-24 0" stroke="#5a5a66" stroke-width="5"/>'
    b += '<path d="M140 34l18-12h8" stroke="#6a4426" stroke-width="7" stroke-linecap="round" fill="none"/>'
    b += '<circle cx="104" cy="80" r="14" fill="#333"/><circle cx="104" cy="80" r="5" fill="#aaa"/>'
    b += '<ellipse cx="62" cy="28" rx="16" ry="10" fill="#ffab4a"/><ellipse cx="94" cy="24" rx="20" ry="12" fill="#5fb548"/><circle cx="118" cy="26" r="9" fill="#e84a4a"/>'
    return svg(170, 104, b, defs)


def d_regadera():
    defs = grad('rg', '#9fe0a0', '#4fa85a')
    b = shadow(46, 68, 36, 5)
    b += '<path d="M20 26h44l-4 40H24z" fill="url(#rg)" stroke="#357a3e" stroke-width="3"/>'
    b += '<path d="M62 34l26-16" stroke="#4fa85a" stroke-width="8" stroke-linecap="round"/><rect x="82" y="10" width="12" height="14" rx="3" fill="#357a3e" transform="rotate(-30 88 17)"/>'
    b += '<path d="M24 30q-18 0-16 16t16 12" stroke="#357a3e" stroke-width="6" fill="none"/>'
    b += '<path d="M28 34h20" stroke="#d8f5d8" stroke-width="4" stroke-linecap="round"/>'
    return svg(98, 74, b, defs)


def d_tomates():
    b = shadow(78, 150, 66, 7)
    for x in (30, 78, 126):
        b += f'<rect x="{x-3}" y="20" width="6" height="130" fill="#b88a5a"/>'
        b += f'<path d="M{x} 145q-24-30 0-60t0-60" stroke="#4f9a3f" stroke-width="6" fill="none"/>'
        for dx, y in [(-14, 60), (14, 92), (-10, 116), (12, 40)]:
            b += f'<path d="M{x} {y+4}q{dx} -10 {dx*1.6:.0f} 4" fill="#5fb548"/>'
        for dx, y, r in [(12, 70, 10), (-12, 100, 11), (10, 124, 9)]:
            b += f'<circle cx="{x+dx}" cy="{y}" r="{r}" fill="#e84a4a"/><circle cx="{x+dx-3}" cy="{y-3}" r="{r*0.3:.1f}" fill="#fff" opacity=".5"/><path d="M{x+dx-4} {y-r+1}l4 3 4-3" stroke="#3f8a35" stroke-width="2" fill="none"/>'
    return svg(156, 158, b)


def d_gallina():
    b = shadow(52, 88, 36, 5)
    b += '<path d="M14 48q0 34 38 34t38-30q-8-6-14 0-4-30-30-28-22-4-32 24z" fill="#fffdf3" stroke="#d8cfae" stroke-width="2"/>'
    b += '<path d="M14 50q-12-8-10-22 10 6 14 14" fill="#fffdf3" stroke="#d8cfae" stroke-width="2"/>'
    b += '<circle cx="72" cy="30" r="13" fill="#fffdf3" stroke="#d8cfae" stroke-width="2"/>'
    b += '<path d="M66 18q2-10 8-6 2-8 8-2 6-2 4 6z" fill="#e84a4a"/><path d="M84 30l12 4-12 4z" fill="#ffb000"/>'
    b += '<path d="M80 38q4 8-2 10" fill="#e84a4a"/><circle cx="76" cy="27" r="2.5" fill="#222"/>'
    b += '<path d="M34 56q12 12 28 0" stroke="#e6dfc4" stroke-width="3" fill="none"/>'
    b += '<path d="M44 80v8M60 80v8" stroke="#ffb000" stroke-width="4" stroke-linecap="round"/>'
    return svg(104, 94, b)


FILES = {
    'garden_bg_estanque': bg_estanque, 'garden_bg_huerto': bg_huerto,
    'deco_puente': d_puente, 'deco_nenufares': d_nenufares, 'deco_patos': d_patos, 'deco_sauce': d_sauce,
    'deco_juncos': d_juncos, 'deco_muelle': d_muelle, 'deco_rana': d_rana, 'deco_pajarera': d_pajarera,
    'deco_cobertizo': d_cobertizo, 'deco_espantapajaros': d_espantapajaros, 'deco_girasoles': d_girasoles,
    'deco_calabazas': d_calabazas, 'deco_carretilla': d_carretilla, 'deco_regadera': d_regadera,
    'deco_tomates': d_tomates, 'deco_gallina': d_gallina,
}

if __name__ == '__main__':
    for name, fn in FILES.items():
        with open(os.path.join(OUT, name + '.svg'), 'w') as f:
            f.write(fn())
    print(len(FILES), 'archivos')
