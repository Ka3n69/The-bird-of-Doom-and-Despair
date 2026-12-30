"""Maps 2 to 4: Aero Lagoon, Pale Castle and Wrath of Heaven. Skies, enemies and bosses."""
import random
from lib import *
from enemies import foe, SIZES
from props import tile, cl, curve, BG

W_ = '#ffffff'
SHELL = ('#ffb0b0', '#ff6b6b', '#d63a55', '#ffe0d6')
PALS = {
    # warm reef-fish colours, so they stand out against the blue sky
    'aero': {
        'normie': ('#ffc27a', '#ff8a3d', '#e0561f', '#ffe9c4'), 'shooter': ('#fff08a', '#ffcf2e', '#ef9d12', '#fffbd6'),
        'sniper': ('#ffa6d2', '#f25aa6', '#b92f7e', '#ffdcee'), 'splitter': ('#c6f58a', '#7fd648', '#46a02e', '#f0ffcf'),
        'tank': SHELL, 'warden': ('#e2d2ff', '#b18cf2', '#7a55cc', '#f4ecff'), 'spinner': ('#ffd9a0', '#ffab4a', '#e8741f', '#fff0d0')},
    # sweets on a Halloween night
    'castle': {
        'normie': ('#ffb469', '#ff8126', '#d8520f', '#ffe2b8'), 'shooter': ('#c9f27a', '#8ed63a', '#559e22', '#efffc9'),
        'sniper': ('#ff9fc4', '#f0508e', '#b02868', '#ffd6e6'), 'splitter': ('#9cf0dc', '#45cdb2', '#1f927f', '#dcfff5'),
        'tank': ('#ffa6a0', '#ef5350', '#b22a3c', '#ffd9d0'), 'warden': ('#fff2c2', '#ffd766', '#d99a2a', '#fffbe6'), 'spinner': ('#ffb0ea', '#e56bd0', '#a63c98', '#ffe0f8')},
    # sunset sherbet
    'heaven': {
        'normie': ('#ffc4d6', '#ff8fb2', '#e05a88', '#fff0f5'), 'shooter': ('#ffdc9a', '#ffb347', '#ea8424', '#fff3d6'),
        'sniper': ('#d4c0ff', '#a582f5', '#7350c8', '#f0e8ff'), 'splitter': ('#b4f0c8', '#66d394', '#36a068', '#e6ffef'),
        'tank': ('#a8c8ff', '#6594f2', '#3c64c4', '#dfeaff'), 'warden': ('#ffb8a8', '#f57f6c', '#c44c48', '#ffe6de'), 'spinner': ('#e8b8ff', '#c07af0', '#8b48c0', '#f8e8ff')},
}
SHIELD = {'aero': ('#ffb3d4', '#f0559a'), 'castle': ('#d5b0ff', '#8450d8'), 'heaven': ('#fff6c4', '#ffc53a')}
for th, pal in PALS.items():
    for kind, n in SIZES.items():
        d = rg('b', *pal[kind][:3]) + lg('sh', (0, SHIELD[th][0]), (1, SHIELD[th][1]))
        for elite in (False, True):
            sheet(f'{th}_{kind}' + ('_elite_fly' if elite else '_fly'), n, n, [foe(n, kind, i, elite, pal, th) for i in range(3 if kind == 'spinner' else 4)], d)


# --- bosses ------------------------------------------------------------------------
def globule(fr, pose, mad):
    """GLOBULE: a wobbly soap-bubble planet with its own little island."""
    c = ('#ffd0e6', '#ff6fa8', '#c92f78', '#ffb52e', '#e07a1a') if mad else ('#c8f6ff', '#3fb8f5', '#1c6cd0', '#7be07a', '#3aa85a')
    a, b = ((27.5, 26.5), (26.5, 27.5))[fr]
    s = rg('q', *c[:3]) + f'<clipPath id="k"><ellipse cx="32" cy="34" rx="{a}" ry="{b}"/></clipPath>'
    s += el(32, 34, a, b, 'url(#q)', 0, O, 1.4)
    land = pa('M36 62 Q34 50 45 47 Q56 43 62 50 L62 64Z', c[3], c[4], 1) + pa('M2 30 Q12 28 12 38 Q10 46 3 46Z', c[3], c[4], 1) + pa('M26 6 Q36 14 48 9 L46 2Z', c[3], c[4], 1)
    s += g(land, '', 'clip-path="url(#k)"') + el(32, 34, a - 2.2, b - 2.2, 'none', 0, W_, 1.1, 'opacity=".55"')
    s += pa('M11.6 25 Q14.4 15.4 23 12.4', 'none', W_, 4, 'opacity=".9"') + el(28.6, 11.4, 1.8, 1.4, W_, x='opacity=".9"')
    s += eye(39.4, 30, 5.6, -1.8, .8) + eye(25.6, 30, 6.4, -1.8, .8)
    if mad:
        s += pa('M18 21.4 L30 25.4 M46 21.6 L36.4 25', 'none', O, 2.6)
    if pose == 'attack':
        s += el(31, 45.6, 6.4, 6 + fr, '#8a2560', 0, O, 1.2) + el(31, 48.6, 3.8, 2.4, '#ff7fa8')
    else:
        s += pa('M24.6 42.6 Q31 48.6 38 42.4', 'none', O, 1.8)
    s += el(16.6, 39, 3, 1.9, '#ff9ec4', x='opacity=".9"') + el(47.4, 39, 2.8, 1.8, '#ff9ec4', x='opacity=".9"')
    return s + el(57.4, 9 - fr, 3.4, 3.4, '#d6f7ff', 0, O, .9, 'fill-opacity=".8"') + el(6 + fr, 8, 2.2, 2.2, '#d6f7ff', 0, O, .8, 'fill-opacity=".8"')


def dolphin(fr, pose, mad):
    """TIDECALLER: a dolphin captain who takes the tide far too seriously."""
    c = ('#ffb08a', '#f0555e', '#ab2c50') if mad else ('#8fe0ff', '#3b9cf2', '#1f5cc0')
    t = [4, -4][fr]
    s = rg('q', *c)
    s += g(pa('M76 50 Q84 46 86 34 Q95 40 92 51 Q96 60 88 68 Q82 60 75 56Z', c[1], O, 1.4), f'rotate({t} 76 52)')
    s += pa('M46 28 Q56 12 66 12 Q62 22 66 34Z', c[2], O, 1.4)
    s += pa('M13 50 Q14 28 42 27 Q66 27 81 49 Q83 53 78 56 Q62 72 40 72 Q16 71 13 50Z', 'url(#q)', O, 1.5)
    s += f'<clipPath id="k"><path d="M13 50 Q14 28 42 27 Q66 27 81 49 Q83 53 78 56 Q62 72 40 72 Q16 71 13 50Z"/></clipPath>' + g(el(37, 74, 34, 16, '#f2fbff'), '', 'clip-path="url(#k)"')
    s += pa('M13 50 Q14 28 42 27 Q66 27 81 49 Q83 53 78 56 Q62 72 40 72 Q16 71 13 50Z', 'none', O, 1.5) + el(52, 34, 8, 2, W_, 14, x='opacity=".55"')
    if pose == 'attack':  # honking
        s += pa('M20 47 Q8 42 2 47 Q8 52 18 53Z', c[1], O, 1.3) + pa('M18 55 Q9 57 5 64 Q14 68 24 60Z', '#f2fbff', O, 1.3) + pa('M18 53 Q12 54 9 59 Q16 61 21 57Z', '#ff7fa8', O, .8)
    else:
        s += pa('M20 48 Q8 46 2.4 52.4 Q8 59 23 58Z', c[1], O, 1.3) + pa('M5 53.4 Q14 55.6 24 52', 'none', O, 1.2)
    s += g(pa('M44 60 Q50 74 60 80 Q62 68 56 58Z', c[2], O, 1.4), f'rotate({t * 2} 50 60)')
    s += eye(37.4, 44, 4.8, -1.4, .7) + eye(26, 44, 5.6, -1.6, .7) + el(34, 54, 3.2, 2, '#ff9ec4', x='opacity=".9"')
    if mad:
        s += pa('M19 35.4 L30.6 39.6 M43 36 L34.4 39.4', 'none', O, 2.6)
    hat = pa('M19 27 Q17 17 26 15 Q40 11 47 19 Q50 23 46 28Z', W_, O, 1.4) + pa('M18 26.4 Q32 21.6 47.4 26.6 L46.6 31.4 Q32 27 18.6 31.4Z', '#2c3f9e', O, 1.2) + pa('M15 33 Q20 28.6 32 28.8 Q26 33.6 15 33Z', '#20307c', O, 1.1)
    return s + g(hat + pa(star(32.6, 19.6, 3.4), '#ffd23f', O, .7), 'rotate(-5 32 24)')


def wing(x, y, k, rot, m, c, dark):
    """Bat wing; m = -1 mirrors it to the left side."""
    return g(pa('M0 0 Q10 -18 27 -17 Q22 -9 25 -1 Q19 -3 17 5 Q12 0 8 8 Q5 5 0 8Z', c, O, 1.3 / k) + pa('M2 1 Q12 -10 25 -15 M9 -4 L16 3', 'none', dark, 1 / k), f'translate({x} {y}) scale({m * k} {k}) rotate({rot})')


def countess(fr, pose, mad):
    """THE COUNTESS: a little vampire hostess with a very big hair-do."""
    c = ('#ff7a6b', '#d63552', '#8f1f45') if mad else ('#b088ff', '#7a48d8', '#4c2a9c')
    hair = ('#c8344a', '#8f1f3c') if mad else ('#5a3a9a', '#3f2676')
    a = [0, -10][fr]
    s = wing(39, 34, .9, a, 1, c[1], c[2]) + wing(25, 34, .9, a, -1, c[1], c[2])
    s += pa('M22 40 Q14 54 12 62 Q17 59 21 62 Q26 59 32 62 Q38 59 43 62 Q47 59 52 62 Q50 54 42 40Z', c[1], O, 1.3)
    s += pa('M27 40 Q22 54 23 61.4 Q28 59.6 32 61.8 Q36 59.6 41 61.4 Q42 54 37 40Z', '#ff9ccc' if not mad else '#ffd27a', O, 1) + el(32, 46, 1.2, 1.2, '#ffd23f', 0, O, .6) + el(32, 51, 1.2, 1.2, '#ffd23f', 0, O, .6)
    s += pa('M14 30 Q9 14 21 9 Q24 2 32 5 Q41 1 44 9 Q55 14 50 30 Q50 40 43 42 L21 42 Q14 40 14 30Z', hair[0], O, 1.4) + pa('M22 9 Q26 12 25 16 M42 9 Q38 12 39 16', 'none', hair[1], 1.3)
    s += el(32, 28, 14.4, 13.2, '#ffeef4', 0, O, 1.2) + pa('M17.8 25 Q22 13.6 32 14.4 Q42 13.6 46.2 25 Q40 21 32 23.4 Q24 21 17.8 25Z', hair[0], O, 1)
    s += eye(37, 28.6, 3.7, -1, .5) + eye(26, 28.6, 4.2, -1, .5) + el(20.8, 34, 2.4, 1.5, '#ff9ec4') + el(42, 34, 2.4, 1.5, '#ff9ec4')
    if mad:
        s += pa('M21.4 23 L29 25.6 M41.6 23 L35 25.4', 'none', O, 1.8)
    if pose == 'attack':
        s += pa('M26.6 34.4 Q31 33.4 36 34.4 Q36 40 31.4 40 Q27 40 26.6 34.4Z', '#8a2560', O, 1)
    else:
        s += pa('M27 35.4 Q31.4 38.4 36 35.4', 'none', O, 1.2)
    s += pa('M28 35 l2 .3 l-1 2.4Z M33.4 35.3 l2 -.3 l-1 2.7Z', W_, O, .5)
    s += pa('M32 42 L25 38.6 L25 45.4Z M32 42 L39 38.6 L39 45.4Z', '#ff4f7d', O, .9) + el(32, 42, 1.6, 1.6, '#ffd23f', 0, O, .7)
    return s + pa('M39 8 Q34 1.6 31.4 4.4 Q30.4 9 32 12.4 Q35 13.4 39 8 Q44 1.6 46.6 4.4 Q47.6 9 46 12.4 Q43 13.4 39 8Z', '#ff4f7d', O, .9) + el(39, 8, 1.9, 1.9, '#ff9ccc', 0, O, .8)


def lord(fr, pose, mad):
    """THE PALE LORD: a sleepy count who takes his coffin everywhere."""
    c = ('#ff8a6b', '#d63552', '#8f1f45') if mad else ('#9a7af0', '#6040c4', '#3c2488')
    a = [0, -9][fr]
    y = [0, 1][fr]
    s = lg('cf', (0, '#e0a064'), (1, '#a8683a')) + lg('cp', (0, c[1]), (1, c[2]))
    s += pa('M34 4 L62 4 L74 24 L66 93 L30 93 L22 24Z', 'url(#cf)', O, 1.6) + pa('M37 9 L59 9 L68.6 25 L62 88 L34 88 L27.4 25Z', '#ff8fb8' if not mad else '#ffb84a', O, 1.1) + ''.join(el(x, yy, .9, .9, '#ffd6e6') for yy in range(16, 84, 10) for x in range(35 + yy // 10 % 2 * 5, 64, 10))
    s += wing(62, 52, 1.12, a, 1, c[1], c[2]) + wing(34, 52, 1.12, a, -1, c[1], c[2])
    s += pa('M34 52 Q26 74 25 91 Q31 87 36 91 Q42 87 48 91 Q54 87 60 91 Q65 87 71 91 Q70 74 62 52Z', 'url(#cp)', O, 1.5)
    s += pa('M40 54 L56 54 L58 84 Q48 88 38 84Z', '#fff6fb', O, 1.1) + pa('M40 54 L48 72 L56 54', 'none', '#e0cfe8', 1) + ''.join(el(48, q, 1.3, 1.3, '#ffd23f', 0, O, .6) for q in (70, 76, 82))
    s += pa('M28 44 L22 34 L40 50Z M68 44 L74 34 L56 50Z', '#ff4f6d', O, 1.2)
    b = el(48, 36, 18, 16.6, '#f3ecff', 0, O, 1.4) + el(29.6, 37, 3.4, 4.4, '#f3ecff', 0, O, 1.1) + el(66.4, 37, 3.4, 4.4, '#f3ecff', 0, O, 1.1)
    b += pa('M30 35 Q27 17 42 17 Q48 12 56 17 Q69 18 66 35 Q63 26 57 25 L48 32 L39 25 Q33 26 30 35Z', '#3f2676' if not mad else '#a32345', O, 1.3) + pa('M37 20 Q42 17.6 46 19', 'none', W_, 1.4, 'opacity=".5"')
    b += eye(54.4, 38, 4.4, -1.2, .6) + eye(41.6, 38, 5, -1.2, .6) + el(35, 45, 2.8, 1.8, '#ff9ec4') + el(60.6, 45, 2.6, 1.7, '#ff9ec4')
    b += pa('M36 31.8 L45.4 34.8 M60 32 L52 34.6', 'none', O, 2) if mad else pa('M36.8 34 Q41.6 31.6 46.4 34.6 M50.4 34.6 Q54.4 32 58.8 34', '#cbb8ee', O, 1.1)
    if pose == 'attack':
        b += pa('M41 45 Q48 43.6 54.6 45 Q54.6 52 48 52 Q41.4 52 41 45Z', '#8a2560', O, 1.1) + el(48, 50, 3, 1.4, '#ff7fa8')
    else:
        b += pa('M41.6 46 Q48 50 54.4 46', 'none', O, 1.4)
    b += pa('M43 45.8 l2.8 .4 l-1.4 3.2Z M50.4 46.2 l2.8 -.4 l-1.4 3.6Z', W_, O, .6)
    s += g(b, f'translate(0 {y})')
    return s + pa('M48 56.4 L39 51.4 L39 61.4Z M48 56.4 L57 51.4 L57 61.4Z', '#ff4f6d', O, 1.1) + el(48, 56.4, 2.2, 2.2, '#ffd23f', 0, O, .8)


def fwing(x, y, k, rot, m, a, b):
    """Feather wing, three rounded rows; m = -1 mirrors it to the left side."""
    return g(pa('M0 0 Q8 -13 26 -12 Q31 -10 27 -6 Q30 -3 24 -1 Q26 3 19 4 Q18 8 11 6.4 Q4 8 0 4Z', a, O, 1.2 / k) + pa('M7 -2 Q15 -7 26 -6.4 M8 2 Q15 -1.6 23.4 -1', 'none', b, 1.2 / k), f'translate({x} {y}) scale({m * k} {k}) rotate({rot})')


def halo(x, y, k, c='#ffd23f'):
    return el(x, y, 9 * k, 2.8 * k, 'none', 0, O, 3.6 * k) + el(x, y, 9 * k, 2.8 * k, 'none', 0, c, 2 * k)


def seraph(fr, pose, mad):
    """SERAPH: a grumpy ball of cloud with far too many wings."""
    c = ('#fff0d8', '#ffc08a', '#ef7f62', '#ff7a5c') if mad else (W_, '#eaf2ff', '#b4c6f5', '#c9d8ff')
    a = [0, -12][fr]
    w = '#ffe0c4' if mad else '#fffaf0'
    s = rg('q', *c[:3])
    for m, x in ((1, 40), (-1, 24)):
        s += fwing(x, 42, .78, 38 - a, m, w, c[3]) + fwing(x, 24, .78, -32 + a, m, w, c[3]) + fwing(x - m, 34, .8, a / 2, m, w, c[3])
    s += pa(scallop(32, 34, 15.6, 9, 6.6, fr * 7), 'url(#q)', O, 1.4) + el(26, 22.6, 4.4, 1.9, W_, -24, x='opacity=".9"')
    s += eye(37.6, 32, 4.4, -1.2, .6) + eye(26.4, 32, 5, -1.2, .6) + el(20.6, 38.6, 2.8, 1.8, '#ff9ec4') + el(43, 38.6, 2.6, 1.7, '#ff9ec4')
    s += pa('M20.6 25 L29.6 28.4 M43 25.4 L35.4 28.4', 'none', O, 2.2 if mad else 1.5)
    s += (el(31.4, 41.4, 3.6, 3.4, '#8a2560', 0, O, 1) + el(31.4, 43, 2, 1.2, '#ff7fa8')) if pose == 'attack' else pa('M27.6 41.6 Q31.6 39.4 35.6 41.6', 'none', O, 1.3)
    return s + halo(32, 11 - fr, 1, '#ff9a3f' if mad else '#ffd23f')


def archangel(fr, pose, mad):
    """THE ARCHANGEL: conductor of the cloud band, armed with a trumpet."""
    c = ('#fff0d8', '#ffb98a', '#ff7a5c') if mad else (W_, '#dfe8ff', '#b9caff')
    hair = ('#ff9a6b', '#e85a48') if mad else ('#ffe28a', '#ffc53a')
    a = [0, -10][fr]
    w = '#ffe0c4' if mad else '#fffaf0'
    s = lg('rb', (0, c[0]), (1, c[1]))
    for m, x in ((1, 57), (-1, 39)):
        s += fwing(x, 62, 1.16, 26 - a, m, w, c[2]) + fwing(x, 50, 1.34, -26 + a, m, w, c[2])
    s += pa('M38 52 Q28 72 25 88 Q31 95 37 90 Q42 95 48 90 Q54 95 59 90 Q65 95 71 88 Q68 72 58 52Z', 'url(#rb)', O, 1.5) + pa('M36 78 L34 87 M48 74 L48 86 M60 78 L62 87', 'none', c[2], 1.4)
    s += pa('M36.6 62 Q48 68 59.4 62 L61 67 Q48 73 35 67Z', '#ffd23f', O, 1.1) + pa(star(48, 67.4, 4.4), W_, O, .9)
    s += pa(scallop(48, 33, 17.4, 9, 7, 10 + fr * 4), hair[0], O, 1.4) + el(48, 38, 15, 13.6, '#ffe2cf', 0, O, 1.3) + pa(scallop(48, 25, 8.4, 6, 5, 0), hair[0], O, 1.1) + el(48, 26, 8, 5.4, hair[0])
    s += eye(53.6, 39, 4, -1.1, .6) + eye(42, 39, 4.6, -1.1, .6) + el(36.6, 45.4, 2.6, 1.7, '#ff9ec4') + el(59.4, 45.4, 2.5, 1.6, '#ff9ec4')
    s += pa('M36.6 32.8 L45.4 35.6 M59 33 L51.4 35.6', 'none', O, 2.2 if mad else 1.4)
    tr = pa('M-20 -7 Q-13 -2 -4 -1.8 L16 -1.8 L16 1.8 L-4 1.8 Q-13 2 -20 7Z', '#ffd23f', O, 1.2) + el(-20, 0, 2.6, 7.4, '#ffb52e', 0, O, 1.1) + rc(2, -5, 9, 10, 'none', 3, O, 3) + rc(2, -5, 9, 10, 'none', 3, '#ffd23f', 1.4) + rc(15.4, -2.6, 2.6, 5.2, '#fff0a8', 1, O, .9)
    if pose == 'attack':
        s += g(tr, f'translate(26 {47 - fr})') + pa(f'M2 {36 - fr} l-1 -5 M1 {47 - fr} l-1 .1 M2 {58 - fr} l-1 5', 'none', '#ffd23f', 1.6) + el(37, 52 - fr, 4, 3.6, '#ffe2cf', 0, O, 1.1)
    else:
        s += pa('M43 47.4 Q47.6 45.2 52 47.4', 'none', O, 1.3) + g(tr, 'translate(33 66) rotate(-58) scale(.9)') + el(35, 62, 4, 3.8, '#ffe2cf', 0, O, 1.1)
    return s + halo(48, 9 - fr, 1.25, '#ff9a3f' if mad else '#ffd23f')


for mad in (False, True):
    m = 'enraged_' if mad else ''
    for pose in ('idle', 'attack'):
        for name, n, f in (('globule', 64, globule), ('countess', 64, countess), ('seraph', 64, seraph), ('tidecaller', 96, dolphin), ('pale_lord', 96, lord), ('archangel', 96, archangel)):
            sheet(f'{name}_{m}{pose}', n, n, [f(i, pose, mad) for i in (0, 1)], res=5 if n == 64 else 4.5)
    sheet(f'tidecaller_{m}leap', 96, 96, [g(dolphin(0, 'idle', mad), 'rotate(-24 48 48)')], res=4.5)
    sheet('globule_split' + ('_enraged' if mad else ''), 32, 32, [g(globule(i, 'idle', mad), 'scale(.5)') for i in (0, 1)], res=7)

ring = lambda i: el(24, 24, 9 + i * 4.4, 4 + i * 1.8, 'none', 0, O, 4.6 - i, f'opacity="{(1, .8, .3, 0)[i]}"') + el(24, 24, 9 + i * 4.4, 4 + i * 1.8, 'none', 0, ('#fff0a8', '#ffd23f', '#ffb52e', '#ffd9a0')[i], 2.8 - i * .6, f'opacity="{1 - i * .2}"')
sheet('halo_ring', 48, 48, [ring(i) for i in range(4)])
puff = lambda i: ''.join(el(24 + d * (.5 + i * .26) * math.cos(q), 24 + d * (.5 + i * .26) * math.sin(q), z * (1, 1.2, 1, .6)[i], z * (1, 1.2, 1, .6)[i], col, 0, None, 0, f'opacity="{(1, 1, .85, .6)[i]}"') for d, q, z, col in ((0, 0, 9, '#c9a8ff'), (11, .3, 6, '#a884f0'), (12, 1.6, 7, '#e2ceff'), (11, 2.8, 6, '#b794f6'), (12, 4, 7, '#d8bfff'), (11, 5.2, 6, '#a884f0'))) + pa(star(24 + 9 * i, 10 - i, 2.4), '#ffe14d', None) + pa(star(12 - 2 * i, 30 + i * 3, 2), '#fff', None)
sheet('teleport_mist', 48, 48, [puff(i) for i in range(4)])
# gift-wrapped coffin planks: an obstacle, stacked upwards
sheet('coffin_tile', 24, 16, [rc(0, 0, 24, 16, '#ffa53d') + rc(0, 0, 24, 2, '#ffd08a') + rc(0, 14.6, 24, 1.4, '#e0761c') + rc(9.4, 0, 5.2, 16, '#8a5cf0') + pa(star(12, 8, 3.6), '#fff3b0', None) + rc(0, 0, 1, 16, O) + rc(23, 0, 1, 16, O) + el(5, 8, 1.2, 1.2, '#fff0c8') + el(19, 8, 1.2, 1.2, '#fff0c8')])


# --- skies ---------------------------------------------------------------------------
def bub(x, y, r):
    return el(x, y, r, r, W_, 0, W_, .8, 'fill-opacity=".16"') + pa(arc(x, y, r * .72, 190, 250), 'none', W_, max(.8, r * .13), 'opacity=".85"') + el(x + r * .4, y + r * .45, r * .13, r * .13, W_, x='opacity=".7"')


def bow(x, y, r, w, o):
    return ''.join(pa(arc(x, y, r - i * w, 180, 360), 'none', c, w + .3, f'opacity="{o}"') for i, c in enumerate(('#ff8f8f', '#ffc27a', '#fff08a', '#a4ec9c', '#8fd8ff', '#c8a8ff')))


# Aero Lagoon: glossy sky, bubbles, a bright bay
far = '<circle cx="176" cy="92" r="46" fill="url(#g)"/>' + el(176, 92, 17, 17, 'url(#u)') + el(170, 90, 1.7, 2.5, '#8a4a1f') + el(182, 90, 1.7, 2.5, '#8a4a1f') + pa('M171 95.5 Q176 102 181 95.5Z', '#c9562b', '#8a4a1f', .8)
far += cl(48, 92, .85) + cl(112, 140, .6) + cl(214, 168, .8) + cl(30, 200, .6, .85) + bow(120, 300, 92, 5, .42) + bub(82, 178, 9) + bub(150, 214, 6) + bub(22, 142, 5) + bub(206, 238, 11) + bub(64, 246, 4)
sheet('bg_aero_far', 240, 428, [rc(0, 0, 240, 428, 'url(#s)') + tile(far)], lg('s', (.11, '#2f9df0'), (.35, '#5cc4fa'), (.6, '#a2e8fb'), (.8, '#dcfaf2')) + '<radialGradient id="g"><stop offset=".3" stop-color="#fffbd0" stop-opacity=".9"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>' + rg('u', '#fff3a0', '#ffd94d', '#ffb52e'), res=BG)


def pod(x, w, t, a, b, dome):
    """Rounded glass tower."""
    s = rc(x, t, w, 200, a, w / 2) + rc(x + w * .64, t + w * .3, w * .36, 200, b, 2) + el(x + w / 2, t + w * .42, w * .5, w * .42, dome) + pa(arc(x + w / 2, t + w * .46, w * .34, 195, 255), 'none', W_, 1.4)
    return s + ''.join(rc(x + w * .18, t + w + 4 + k * 13, w * .64, 5, '#d8f8ff', 2.5) for k in range(6))


sea = lambda x: 336 + 1.6 * math.sin(x / 240 * 16 * math.pi)
isle = lambda x, k: g(pa('M-26 4 Q-14 -10 2 -9 Q18 -9 26 4Z', '#8fe08a', None) + pa('M-29 5 Q0 0 29 5 Q0 11 -29 5Z', '#ffe9a8', None) + pa('M2 -8 Q6 -20 3 -30', 'none', '#c98a52', 2.6) + ''.join(g(pa('M0 0 Q8 -7 15 1 Q8 -1 0 0Z', '#4fc66e', None), f'translate(3 -30) rotate({r})') for r in (0, 60, 125, 180, 240, 300)), f'translate({x} 338) scale({k})')
md = pod(14, 22, 246, '#e4f6ff', '#bfe4f8', '#8fdcff') + pod(42, 16, 276, '#d2f4ea', '#a8e2d4', '#86e6c4') + pod(92, 24, 228, '#fff', '#cfe6fb', '#ffc2dc') + pod(122, 17, 262, '#dff0ff', '#b8dcf6', '#8fdcff') + pod(176, 20, 254, '#e2fbf2', '#b4e8d6', '#86e6c4') + pod(204, 22, 236, '#eef4ff', '#c6d8f8', '#ffd98a')
md += pa(curve(sea), 'url(#w)', None) + isle(66, .9) + isle(158, 1.1) + ''.join(rc(x, y, w, 1.8, W_, .9, None, 0, 'opacity=".55"') for x, y, w in ((12, 352, 22), (104, 350, 16), (196, 354, 24), (40, 368, 18), (130, 372, 26), (214, 376, 16)))
sheet('bg_aero_mid', 240, 428, [md], lg('w', (0, '#6fe0ee'), (.4, '#38bfe4'), (1, '#2a9fd8')), res=BG)
hs = lambda x: 386 - 6 * math.sin(x / 240 * 4 * math.pi + 1) - 3 * math.sin(x / 240 * 10 * math.pi)
rn, fl = random.Random(5), ''
for i in range(13):
    x = rn.randrange(8, 232)
    y = hs(x) + rn.randrange(9, 19)
    fl += pa(star(x, y, 2.4, 5, .5, i * 31), rn.choice(('#ff8f7a', '#ff9dcb', '#fff')), None) if i % 2 else pa(f'M{x - 2.4} {y} A2.4 2.4 0 0 1 {x + 2.4} {y} L{x} {y + 2}Z', rn.choice(('#ffb3d9', '#c8a8ff')), None)
sheet('bg_aero_near', 240, 428, [pa(curve(lambda x: hs(x) - 4), W_, None, 0, 'opacity=".75"') + pa(curve(hs), 'url(#n)', None) + fl], lg('n', (0, '#fff0b8'), (.5, '#ffdc8a'), (1, '#f5c264')), res=BG)

# Pale Castle: a Halloween party under a sleepy moon
far = '<circle cx="66" cy="112" r="62" fill="url(#g)"/>' + el(66, 112, 32, 32, 'url(#u)') + el(80, 98, 5, 4.4, '#ecd9a0', x='opacity=".8"') + el(52, 128, 4, 3.4, '#ecd9a0', x='opacity=".8"') + el(84, 124, 3, 2.6, '#ecd9a0', x='opacity=".8"')
far += pa('M53 110 Q57 114 61 110 M71 110 Q75 114 79 110', 'none', '#8a6a4a', 1.9) + pa('M61 119 Q66 123.6 71 119', 'none', '#8a6a4a', 1.7) + el(52, 117, 3.4, 2.2, '#ffb0a0', x='opacity=".8"') + el(80, 117, 3.4, 2.2, '#ffb0a0', x='opacity=".8"')
rn = random.Random(8)
far += ''.join(pa(star(rn.randrange(4, 236), rn.randrange(58, 270), rn.choice((1.2, 1.7, 2.4))), '#fff3b8', None, 0, f'opacity="{rn.choice((.6, .85, 1))}"') for _ in range(34))
bat = lambda x, y, k: g(pa('M0 0 Q-3 -5 -12 -5 Q-9 -1 -10 3 Q-6 0 -4 4 Q-2 2 0 4 Q2 2 4 4 Q6 0 10 3 Q9 -1 12 -5 Q3 -5 0 0Z', '#3c2a86', None) + el(-1.4, .6, .7, .8, '#fff') + el(1.4, .6, .7, .8, '#fff'), f'translate({x} {y}) scale({k})')
far += bat(150, 92, 1) + bat(196, 128, .75) + bat(172, 172, .6) + ''.join(g(cl(0, 0, k, .22), f'translate({x} {y})') for x, y, k in ((190, 96, 1), (110, 196, .9), (30, 214, .7)))
sheet('bg_castle_far', 240, 428, [rc(0, 0, 240, 428, 'url(#s)') + tile(far)], lg('s', (.11, '#3a2f8f'), (.4, '#5a43b4'), (.65, '#9059c0'), (.85, '#e07fae'), (1, '#ffae8a')) + '<radialGradient id="g"><stop offset=".4" stop-color="#fff2c0" stop-opacity=".55"/><stop offset="1" stop-color="#fff2c0" stop-opacity="0"/></radialGradient>' + rg('u', '#fffbe0', '#fff0b8', '#f0d68c'), res=BG)


def keep(x, w, t, a, b, r, rd, lean=0):
    """Wonky castle tower with lit windows."""
    f = x + w / 2 + lean
    s = rc(x, t, w, 260, a) + rc(x + w * .66, t, w * .34, 260, b) + pa(f'M{x - 4} {t + 1} Q{f - 2} {t - w * .7} {f} {t - w * 1.9} Q{f + 2} {t - w * .7} {x + w + 4} {t + 1} Q{x + w / 2} {t + 5} {x - 4} {t + 1}Z', r, None)
    s += pa(f'M{f} {t - w * 1.9} Q{f + 2} {t - w * .7} {x + w + 4} {t + 1} Q{x + w * .9} {t + 3} {x + w * .7} {t + 3} Q{x + w * .8} {t - w * .6} {f} {t - w * 1.9}Z', rd, None) + el(f, t - w * 1.9, 1.8, 1.8, '#ffd23f')
    return s + ''.join(pa(f'M{x + w * .3} {y + 9} L{x + w * .3} {y + 3} A{w * .16} {w * .18} 0 0 1 {x + w * .62} {y + 3} L{x + w * .62} {y + 9}Z', '#ffc94d', None) for y in range(int(t) + 12, int(t) + 130, 27))


K1, K2 = ('#7a62d2', '#674fc0', '#ff8a4a', '#e56a34'), ('#6a56c6', '#5a46b2', '#e56bb0', '#c44c94')
hc = lambda x: 344 - 9 * math.sin(x / 240 * 4 * math.pi + 2) - 5 * math.sin(x / 240 * 6 * math.pi)
wall = ''.join(rc(x, 296, 9, 10, '#6650be') for x in range(98, 178, 14)) + rc(96, 303, 86, 80, '#6650be')
sheet('bg_castle_mid', 240, 428, [wall + keep(20, 18, 262, *K2, -3) + keep(100, 22, 232, *K1, 3) + keep(134, 14, 282, *K2) + keep(160, 20, 250, *K1, -3) + keep(210, 15, 274, *K2, 2) + pa(curve(hc), 'url(#h)', None)], lg('h', (0, '#6a4bbd'), (1, '#4c3399')), res=BG)
hn = lambda x: 382 - 7 * math.sin(x / 240 * 4 * math.pi + .4) - 3 * math.sin(x / 240 * 8 * math.pi)
pump = lambda x, k: g(rc(-1, -9.6, 2.4, 4, '#5fae4a', 1) + el(-4.4, 0, 4.4, 5.8, '#f07a1c') + el(4.4, 0, 4.4, 5.8, '#f07a1c') + el(0, 0, 4.6, 6.2, '#ff9a35') + pa('M-4.4 -1.4 l1.4 -2 l1.4 2Z M1.6 -1.4 l1.4 -2 l1.4 2Z M-4 1.4 Q0 5.4 4 1.4Z', '#fff0a0', None), f'translate({x} {hn(x) - 3 * k}) scale({k})')
near = pa(curve(hn), 'url(#n)', None) + pa(curve(lambda x: hn(x) + 16), '#2f8a72', None, 0, 'opacity=".6"') + pump(38, 1.3) + pump(54, .9) + pump(150, 1.15) + pump(212, .95)
near += ''.join(g(rc(-1.4, -8, 2.8, 9, '#fff3e0', 1.2) + el(0, -8, 5.2, 3.4, c) + el(-1.6, -9, 1, .8, W_) + el(1.8, -7.8, .8, .6, W_), f'translate({x} {hn(x) + 1})') for x, c in ((84, '#ff6fa5'), (94, '#b088ff'), (182, '#ff6fa5')))
sheet('bg_castle_near', 240, 428, [near], lg('n', (0, '#63cfa0'), (.4, '#3fa886'), (1, '#33937a')), res=BG)

# Wrath of Heaven: golden morning above the clouds
rays = ''.join(pa(f'M120 96 L{120 + 420 * math.cos(q):.1f} {96 + 420 * math.sin(q):.1f} L{120 + 420 * math.cos(q + .13):.1f} {96 + 420 * math.sin(q + .13):.1f}Z', '#fff', None, 0, 'opacity=".2"') for q in [i * math.pi / 12 for i in range(24)])
far = '<circle cx="120" cy="96" r="50" fill="url(#g)"/>' + el(120, 96, 18, 18, 'url(#u)') + el(114, 94, 1.8, 2.6, '#8a4a1f') + el(126, 94, 1.8, 2.6, '#8a4a1f') + pa('M115 99.5 Q120 106 125 99.5Z', '#c9562b', '#8a4a1f', .8)
far += cl(40, 130, .9) + cl(200, 118, .75) + cl(170, 196, .95) + cl(64, 226, .8) + cl(226, 262, .7)
sheet('bg_heaven_far', 240, 428, [f'<clipPath id="fr"><rect width="240" height="428"/></clipPath>' + rc(0, 0, 240, 428, 'url(#s)') + g(rays, '', 'mask="url(#fd)"') + tile(far)], lg('s', (.11, '#7cc8f5'), (.35, '#b5e2f7'), (.58, '#fdf0cf'), (.8, '#ffd3b0'), (1, '#ffc0c4')) + '<linearGradient id="fm" x1="0" x2="1"><stop offset="0" stop-color="#000"/><stop offset=".3" stop-color="#fff"/><stop offset=".7" stop-color="#fff"/><stop offset="1" stop-color="#000"/></linearGradient><mask id="fd"><rect width="240" height="428" fill="url(#fm)"/></mask><radialGradient id="g"><stop offset=".3" stop-color="#fffbd0"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>' + rg('u', '#fff3a0', '#ffd94d', '#ffb52e'), res=BG)


def pillar(x, w, t, hue):
    s = rc(x, t, w, 260, '#fffaf0') + rc(x + w * .66, t, w * .34, 260, hue) + ''.join(rc(x + w * q, t + 8, w * .07, 250, hue) for q in (.2, .42))
    return s + rc(x - 4, t - 5, w + 8, 6, '#ffd86b', 3) + rc(x - 2, t + 1, w + 4, 4, '#fff', 2) + pa(star(x + w / 2, t - 11, 5), '#ffd23f', None)


def puffs(y, seed, cols, z):
    rn, s = random.Random(seed), ''
    xs = [(i * 240 / 13 + rn.uniform(-3, 3), rn.uniform(-3, 3), rn.uniform(.85, 1.2)) for i in range(13)]
    return tile(''.join(el(x, y + dy + 1.6, z * k, z * k * .82, cols[1]) for x, dy, k in xs)) + tile(''.join(el(x - 1, y + dy + 4, z * k * .94, z * k * .8, cols[0]) for x, dy, k in xs)) + rc(0, y + 5, 240, 428 - y, cols[0])


sheet('bg_heaven_mid', 240, 428, [bow(118, 356, 74, 6, .6) + pillar(24, 17, 262, '#ecd8c8') + pillar(88, 14, 292, '#e6d4e8') + pillar(150, 18, 240, '#ecd8c8') + pillar(206, 14, 284, '#e6d4e8') + puffs(352, 4, ('#ffeef2', '#f6c9d8'), 13)], res=BG)
sheet('bg_heaven_near', 240, 428, [puffs(392, 9, ('#ffffff', '#cfdcff'), 12) + ''.join(pa(star(x, y, 2.4), c, None) for x, y, c in ((20, 402, '#ffd86b'), (74, 398, '#ffb3d0'), (128, 403, '#ffd86b'), (176, 399, '#b8d0ff'), (222, 402, '#ffb3d0')))], res=BG)
