"""Night Spires enemies, their gold elites, and the two bosses."""
from lib import *

PAL = {
    'normie':   ('#ff9dbb', '#ff5d8f', '#d92a68', '#ffd3e2'),
    'shooter':  ('#ffd06b', '#ffa02b', '#ee6a14', '#ffedc0'),
    'sniper':   ('#ffa0a0', '#f2505c', '#b8264a', '#ffd6d0'),
    'splitter': ('#b8f58a', '#5fd35a', '#2a9e52', '#eaffc8'),
    'tank':     ('#c79bff', '#965af0', '#6530c4', '#e4d2ff'),
    'warden':   ('#dfe6ff', '#a9b6ea', '#6c78c4', '#f4f6ff'),
    'spinner':  ('#9ad8ff', '#3f9cf5', '#2560c8', '#d6eeff'),
}


def crown(x, y, k=1.):
    return pa(f'M{x - 3 * k} {y} L{x - 3.4 * k} {y - 3 * k} L{x - 1.5 * k} {y - 1.6 * k} L{x} {y - 3.8 * k} L{x + 1.5 * k} {y - 1.6 * k} L{x + 3.4 * k} {y - 3 * k} L{x + 3 * k} {y}Z', '#ffe14d', O, .7)


def foe(n, kind, fr, elite, pal=PAL, theme=''):
    """theme: '' (map 1), 'aero' (swim goggles), 'castle' (bat costume), 'heaven' (halo)."""
    p = pal[kind]
    k = {24: 1, 28: 1.17, 32: 1.33}[n]
    cx, cy, r = {24: (12.5, 12.8, 7.6), 28: (14.6, 15, 9.4), 32: (16.2, 17, 11.4)}[n]
    ol, ow = (GOLD, 1.5) if elite else (O, .95)
    hat = cy - r
    s = ''
    if kind == 'spinner':
        return spinner(fr, elite, theme)
    s += pa(f'M{cx + r * .7} {cy - 1 * k} Q{cx + r + 4 * k} {cy - 1.5 * k} {cx + r + 2.6 * k} {cy + 1.4 * k} Q{cx + r + 4 * k} {cy + 3.4 * k} {cx + r * .7} {cy + 4 * k}Z', p[2], ol, .8)
    if theme == 'castle':  # bat-costume ears
        for m in (-1, 1):
            s += pa(f'M{cx + m * r * .82} {cy - r * .5} L{cx + m * r * .78} {hat - 3 * k} L{cx + m * r * .2} {hat + 1.2 * k}Z', p[2], ol, .9) + pa(f'M{cx + m * r * .68} {cy - r * .72} L{cx + m * r * .69} {hat - .9 * k} L{cx + m * r * .4} {hat + 1.2 * k}Z', p[3], None)
    if theme == 'heaven' and not elite:
        hy = hat - (3.6 if kind == 'tank' else 3.2 if kind == 'splitter' else 1.6 * k)
        s += el(cx + 1, hy, 4.6 * k, 1.35 * k, 'none', 0, O, 2.3) + el(cx + 1, hy, 4.6 * k, 1.35 * k, 'none', 0, '#ffd23f', 1.2)
    if theme == 'aero' and kind not in ('tank', 'warden'):  # snorkel
        s += pa(f'M{cx + r * .55} {cy - 1} L{cx + r * .72} {hat - 1.6 * k}', 'none', O, 3) + pa(f'M{cx + r * .55} {cy - 1} L{cx + r * .72} {hat - 1.6 * k}', 'none', '#ff4f6d', 1.5)
    if kind in ('normie', 'shooter') and not elite and theme in ('', 'aero'):
        s += pa(f'M{cx - 2.6} {hat + 1} Q{cx - 4} {hat - 2.6} {cx - 1.6} {hat - 2.4} Q{cx - .2} {hat - 4} {cx + 1} {hat - 1.8} Q{cx + 3.4} {hat - 2} {cx + 2.4} {hat + 1}Z', p[2], O, .8)
    s += el(cx, cy, r, r * .97, 'url(#b)', 0, ol, ow)
    s += f'<clipPath id="k"><ellipse cx="{cx}" cy="{cy}" rx="{r - .45}" ry="{r * .97 - .45}"/></clipPath>' + g(el(cx - 2 * k, cy + r * .8, r * .68, r * .5, p[3]), '', 'clip-path="url(#k)"')
    s += el(cx + r * .35, cy - r * .6, 1.7 * k, .8 * k, '#fff', 25, x='opacity=".7"')
    if kind == 'tank':  # saucepan helmet
        s += pa(f'M{cx - r - .6} {cy - 4.4} Q{cx - r + 1} {hat - 2.4} {cx} {hat - 2.4} Q{cx + r - 1} {hat - 2.4} {cx + r + .6} {cy - 4.4} Q{cx} {cy - 7.4} {cx - r - .6} {cy - 4.4}Z', '#9fd8e8', ol, .95)
        s += '' if elite or theme == 'heaven' else el(cx, hat - 2.6, 1.7, 1.5, '#ff5d8f', 0, O, .8)
        s += el(cx - 4.5, cy - 9.2, 2.6, 1, '#fff', -22, x='opacity=".8"')
    if kind == 'splitter':  # just hatched: shell cap on top, shell pants below
        s += pa(f'M{cx - 6} {hat + 3.4} Q{cx - 5.6} {hat - 2.4} {cx} {hat - 2.4} Q{cx + 5.6} {hat - 2.4} {cx + 6} {hat + 3.4} L{cx + 3.4} {hat + 1.8} L{cx + 1.2} {hat + 3.8} L{cx - 1.2} {hat + 1.8} L{cx - 3.4} {hat + 3.8}Z', '#fff8e6', O, .8)
        s += el(cx - 1.8, hat - .4, 1, .7, '#ffd0e4') + el(cx + 2.6, hat + .2, .8, .6, '#bfe8ff')
    q = {24: 2.7, 28: 3.2, 32: 3.6}[n]
    ex, ey = cx - 3.2 * k, cy - 1.6 * k + (1.4 if kind == 'tank' else .4 if kind == 'splitter' else 0)
    if theme == 'aero' and kind != 'sniper':  # swim goggles
        s += pa(f'M{ex + 6 * k} {ey} L{cx + r * .96} {ey + .4}', 'none', '#2b6fe0', 1.7 * k) + rc(ex - q * 1.35, ey - q * 1.4, 4.6 * k + q * 2.5, q * 2.85, '#8fe9ff', q * 1.2, O, .9)
    s += eye(ex + 4.6 * k, ey + .2, q * .88, -.7 * k, .4)
    if kind == 'sniper':  # big toy spyglass on one eye
        s += rc(ex - 7.6, ey - 2, 5.2, 4, '#ffd23f', .8, O, .8) + rc(ex - 3.4, ey - 2.9, 4.6, 5.8, '#58c9ff', 1.2, O, .8) + rc(ex - 9, ey - 2.6, 1.9, 5.2, '#ff4f6d', .7, O, .8) + pa(star(ex - 1.1, ey, 1.6), '#fff', None)
    else:
        s += eye(ex, ey, q, -.7 * k, .4)
    if kind in ('normie', 'warden', 'tank') and elite:
        s += pa(f'M{ex - q} {ey - q * 1.2} L{ex + q * .8} {ey - q * .75} M{ex + 4.6 * k + q * .9} {ey - q * 1.15} L{ex + 4.6 * k - q * .6} {ey - q * .75}', 'none', O, 1.1)
    s += el(cx + 2 * k, cy + 3 * k, 1.4 * k, .9 * k, p[3], x='opacity=".85"')
    if kind == 'shooter':  # cork popgun
        y = cy + 2.8
        s += rc(2.4, y - 2, 6.6, 4, '#58c9ff', 1, O) + rc(4.6, y - 1.6, 1.4, 3.2, '#ffe14d') + rc(.9, y - 2.7, 2, 5.4, '#ff4f6d', 1, O)
    else:
        z = cx - r
        s += pa(f'M{z + 3.6 * k} {cy + .8 * k} Q{z - 1 * k} {cy + .6 * k} {z - 2.2 * k} {cy + 2.9 * k} Q{z + .6 * k} {cy + 4.6 * k} {z + 3.6 * k} {cy + 4.3 * k}Z', '#ffd23f', O, .8)
    if theme == 'castle' and kind != 'shooter':  # two tiny fangs under the beak
        for m in (2.2, 4):
            s += pa(f'M{cx - r + m * k} {cy + 4.1 * k} l{1.5 * k} 0 l{-.7 * k} {1.9 * k}Z', '#fff', O, .5)
    if kind == 'splitter':
        s += pa(f'M{cx - r * .96} {cy + 4.4} L{cx - 5.4} {cy + 3} L{cx - 2.8} {cy + 5.2} L{cx} {cy + 3.2} L{cx + 2.8} {cy + 5.2} L{cx + 5.4} {cy + 3} L{cx + r * .96} {cy + 4.4} Q{cx + r * .7} {cy + r + .3} {cx} {cy + r + .3} Q{cx - r * .7} {cy + r + .3} {cx - r * .96} {cy + 4.4}Z', '#fff8e6', ol, .85) + el(cx - 3, cy + 7, 1, .7, '#bfe8ff') + el(cx + 3.4, cy + 7, 1.1, .8, '#ffd0e4')
    if kind == 'warden':  # dustbin-lid shield with a star
        s += el(3.6, 17, 2.9, 12.4, 'url(#sh)', 0, O, 1) + el(3.1, 17, 1.5, 9.4, 'none', 0, '#eaffff', .7) + pa(star(3.3, 17, 2.4, k=.5), '#ffe14d', O, .5)
    a = [35, 0, -35, 0][fr]
    wx, wy = cx + 4.4 * k, cy + 2.6 * k
    if theme == 'castle':
        s += g(pa(f'M{wx - 2.6 * k} {wy - 2 * k} L{wx + 4.6 * k} {wy - 2.6 * k} Q{wx + 3 * k} {wy - .4 * k} {wx + 3.6 * k} {wy + 1.6 * k} Q{wx + 1.8 * k} {wy + .8 * k} {wx + 1 * k} {wy + 3 * k} Q{wx - .8 * k} {wy + 1.4 * k} {wx - 2.6 * k} {wy + 2 * k}Z', p[2], O, .8), f'rotate({-a} {wx - 2} {wy})')
    else:
        s += g(pa(f'M{wx - 2.6 * k} {wy - 1.6 * k} Q{wx + 2 * k} {wy - 2.8 * k} {wx + 4 * k} {wy + .2 * k} Q{wx + 2.8 * k} {wy + .8 * k} {wx + 2.2 * k} {wy + 1.6 * k} Q{wx - 2.6 * k} {wy + 3 * k} {wx - 2.6 * k} {wy - 1.6 * k}Z', p[1], O, .8), f'rotate({-a} {wx - 2} {wy})')
    if elite:
        s += crown(cx + .5, hat + (-1.6 if kind in ('tank', 'splitter') else .9), {24: .85, 28: .8, 32: .9}[n])
    return s


def spinner(fr, elite, theme=''):
    """A dizzy ball-bird in a spiky star rubber ring."""
    ol = GOLD if elite else O
    ring = {'aero': '#ff7ab0', 'castle': '#a8ef6a', 'heaven': '#fff'}.get(theme, '#ffe14d')
    s = pa(star(14, 14, 13, 8, .68, -90 + fr * 15), ring, ol, 1.2 if elite else .9) + el(14, 14, 8.2, 8, 'url(#b)', 0, O, .9)
    s += g(pa('M14 6 Q18 10 14 14 Q10 18 14 22', 'none', '#d6eeff', 1.6, 'opacity=".55"'), f'rotate({fr * 40} 14 14)')
    s += eye(16.6, 12.6, 2.5, -.4, .3) + eye(11.4, 12.4, 2.9, -.4, .5)
    s += pa('M8.4 15.4 Q5.4 15.6 5 17.4 Q7.4 18.8 9.6 18Z', '#ffd23f', O, .7) + el(14.6, 17.4, 1.3, .8, '#d6eeff')
    return s


SIZES = {'normie': 24, 'shooter': 24, 'sniper': 24, 'splitter': 28, 'tank': 32, 'warden': 32, 'spinner': 28}
for kind, n in SIZES.items():
    d = rg('b', *PAL[kind][:3]) + lg('sh', (0, '#9beeff'), (1, '#3aa8f0'))
    for elite in (False, True):
        sheet(kind + ('_elite_fly' if elite else '_fly'), n, n, [foe(n, kind, i, elite) for i in range(3 if kind == 'spinner' else 4)], d)


def grim(pose, fr, mad):
    """GRIMBEAK: a huge grump with a ruffled feather mane."""
    c = ('#ff8a5c', '#f0405a', '#b01c4c', '#ffcf3f', '#ff9a1f') if mad else ('#c79bff', '#8a50e6', '#5a2ab4', '#ff9dcb', '#e0559c')
    sq = pose == 'lunge'
    s = pa(scallop(33, 32, 24.5, 14, 6.2, fr * 6), c[4], O, 1.3) + pa(scallop(33, 32, 21, 14, 5, 13 + fr * 6), c[3], O, 1)
    s += f'<radialGradient id="q" cx=".38" cy=".28" r=".85"><stop offset="0" stop-color="{c[0]}"/><stop offset=".5" stop-color="{c[1]}"/><stop offset="1" stop-color="{c[2]}"/></radialGradient>'
    s += el(33, 32, 19.6, 19, 'url(#q)', 0, O, 1.3) + el(29, 46, 11, 4.6, '#fff', x='opacity=".22"') + el(42, 20, 4.4, 1.9, '#fff', 30, x='opacity=".6"')
    s += eye(38.5, 27, 5.8, -2, 1.4, .5) + eye(26, 27, 6.8, -2, 1.4, .5)
    s += pa('M17.6 18.6 Q24 17.6 31.4 24 M46 19.4 Q41 18.6 35.4 23.6', 'none', O, 3.2)
    if pose == 'attack':
        s += pa('M22 34 Q8 31 3 37.5 Q12 38 21 39.4Z', '#ffc93a', O, 1.2) + pa('M21 39.2 Q13 40 7.6 47 Q18 49.6 25 43.4Z', '#ff9f2e', O, 1.2) + pa('M20.6 39.4 Q14 40.4 11.6 44 Q18 45 21.6 42Z', '#ff6f9c', O, .8)
    else:
        s += pa('M22.6 34 Q8 31.6 2.6 39.4 Q12 45.6 24 43Z', '#ffc93a', O, 1.2) + pa('M6 39.6 Q14 40.6 22 38.6', 'none', '#d9801a', 1.1)
    s += el(43, 36, 3, 1.9, '#ff9ec4', x='opacity=".8"')
    if mad:  # steam puffs
        s += el(52 + fr, 9 - fr, 3.4, 2.8, '#fff', 0, O, .8) + el(57 + fr, 5.6 - fr, 2, 1.7, '#fff', 0, O, .7) + el(13 - fr, 8 - fr, 3, 2.5, '#fff', 0, O, .8)
    if sq:
        s = pa('M58 20 L63 20 M57 32 L63 32 M58 44 L63 44', 'none', '#fff', 1.6) + g(s, 'translate(-1 5.5) scale(.96 .83)')
    return s


def king(pose, fr, mad):
    """HOLLOW KING: a wobbly little ghost lost in a big suit of armour, with a candy-cane sword."""
    gh = ('#fff6c0', '#ffc04a', '#ff7a3a') if mad else ('#ffffff', '#b8f0ff', '#5cc0f5')
    cape = ('#ff5d6f', '#c42a50') if mad else ('#9a6cf5', '#6a3cc8')
    d = lambda i, a: f'<linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{a[0]}"/><stop offset="1" stop-color="{a[-1]}"/></linearGradient>'
    w = [0, 1.4][fr]
    s = d('gh', gh) + d('cp', cape) + d('ar', ('#f2f5ff', '#9aa6dc'))
    s += pa(f'M34 42 Q26 66 {27 - w} 88 Q33 84 38 88 Q44 84 50 88 Q56 84 62 88 Q68 84 {75 + w} 87 Q74 62 68 42Z', 'url(#cp)', O, 1.4)
    s += pa(f'M42 76 Q{42 + w} 92 39 93 Q46 95 50 92 Q56 95 61 92.6 Q58 90 {59 - w} 76Z', 'url(#gh)', O, 1.2)
    s += pa('M34 42 Q34 72 51 78 Q68 72 68 42Z', 'url(#ar)', O, 1.4) + pa('M51 46 L51 76', 'none', '#8590cc', 1) + pa(star(51, 58, 7), '#ffd23f', O, 1)
    s += pa(f'M36 44 Q{36 + w} 18 51 16 Q66 18 {66 - w} 44 Q51 50 36 44Z', 'url(#gh)', O, 1.4) + el(42, 24, 3, 1.5, '#fff', -40, x='opacity=".9"')
    s += eye(57, 30, 4, -1.2, .8) + eye(46, 30, 4.8, -1.4, .8)
    if mad:
        s += pa('M40 22.6 L49.4 26.4 M62 23 L54 26.4', 'none', O, 2)
    s += (el(49, 40, 4.4, 3.2, '#7a2a6c', 0, O, 1) + el(49, 41.6, 2.6, 1.3, '#ff6f9c')) if pose == 'attack' else pa('M45 39.4 Q49 42.6 54 39.4', 'none', O, 1.3)
    s += el(61.6, 37, 2.4, 1.5, '#ff9ec4') + el(40.4, 37.4, 1.8, 1.2, '#ff9ec4')
    y = 16 - w
    s += g(pa(f'M39 {y + 2} L37 {y - 9} L43.4 {y - 4} L51 {y - 12} L58.6 {y - 4} L65 {y - 9} L63 {y + 2} Q51 {y + 5.4} 39 {y + 2}Z', '#ffd23f', O, 1.3) + el(51, y - .6, 2, 2, '#ff4f6d', 0, O, .8) + el(43.6, y - .6, 1.4, 1.4, '#58c9ff', 0, O, .7) + el(58.4, y - .6, 1.4, 1.4, '#58c9ff', 0, O, .7), 'rotate(-5 51 12)')
    s += el(70, 47, 9, 7.4, 'url(#ar)', 0, O, 1.4) + el(68, 44, 3.4, 1.6, '#fff', -20, x='opacity=".8"')
    cane = rc(-3, -42, 6, 44, 'url(#cn)', 3, O, 1.2) + rc(-8, -1.6, 16, 4, '#ffd23f', 2, O, 1.1) + rc(-1.8, 2, 3.6, 7, '#8a5cf0', 1.6, O, 1)
    s += '<pattern id="cn" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#fff"/><rect width="4" height="8" fill="#ff4f7d"/></pattern>'
    s += g(cane, 'translate(33 52) rotate(-90) scale(.72)') if pose == 'attack' else g(cane, 'translate(27 50) rotate(180) scale(.94)')
    hy = 52 if pose == 'attack' else 50
    s += el(33, 46, 9, 7.4, 'url(#ar)', 0, O, 1.4) + el(31, 43, 3.4, 1.6, '#fff', -20, x='opacity=".8"') + el(33 if pose == 'attack' else 27, hy + 3, 4.2, 3.8, 'url(#ar)', 0, O, 1.2)
    return s


for mad in (False, True):
    m = 'enraged_' if mad else ''
    sheet(f'grimbeak_{m}idle', 64, 64, [grim('idle', i, mad) for i in (0, 1)])
    sheet(f'grimbeak_{m}attack', 64, 64, [grim('attack', i, mad) for i in (0, 1)])
    sheet(f'grimbeak_{m}lunge', 64, 64, [grim('lunge', 0, mad)])
    sheet(f'hollow_king_{m}idle', 96, 96, [king('idle', i, mad) for i in (0, 1)], res=4.5)
    sheet(f'hollow_king_{m}attack', 96, 96, [king('attack', i, mad) for i in (0, 1)], res=4.5)
