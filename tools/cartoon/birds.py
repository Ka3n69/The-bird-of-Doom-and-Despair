"""The three playable birds, their skins, and the weapon gear they wear (32x32 grid)."""
from lib import *

# body light, body, body dark, wing light, wing, belly, tuft
LOOKS = {
    'grit':        ('#a5f3ff', '#35d2ff', '#1192e6', '#c2f6ff', '#5cd8ff', '#fff3d1', '#1fa8f0'),
    'grit_ember':  ('#ffc09a', '#ff6b57', '#d92a4e', '#ffe08a', '#ffa02b', '#fff0c9', '#ff9a1f'),
    'grit_void':   ('#8d7bea', '#4a3aa8', '#2b1c70', '#e3b8ff', '#b06cf5', '#cfc4ff', '#b06cf5'),
    'boomer':      ('#ffd28a', '#ff9a3c', '#e8621c', '#ffe2a8', '#ffb95c', '#fff3d1', '#e8621c'),
    'boomer_army': ('#c4e88a', '#7cbf4e', '#4a8c3a', '#e0f5a8', '#a3d865', '#fbf6c8', '#4a8c3a'),
    'boomer_gold': ('#fff6b0', '#ffd83a', '#f0a010', '#ffffff', '#ffeb8a', '#fffbe0', '#f0a010'),
    'zip':         ('#ffc4e6', '#ff7fc2', '#d94a9e', '#e6c8ff', '#c08cf8', '#fff0f8', '#c08cf8'),
    'zip_neon':    ('#d6ffb0', '#6fe86a', '#22b573', '#b8fff2', '#3fe0d0', '#f6ffd8', '#3fe0d0'),
    'zip_ghost':   ('#ffffff', '#eef0ff', '#b4b8e6', '#ffffff', '#c9cdf5', '#ffffff', '#9aa0dc'),
}
HELMETS = {'boomer': ('#ffe14d', '#f0a81e'), 'boomer_army': ('#5f9e48', '#3d7436'), 'boomer_gold': ('#fff6c0', '#ff8fb8')}


def bird(look, fr, fly):
    kind = look.split('_')[0]
    s = ''
    if fly:
        n = [8, 10, 7, 9][fr]
        s += pa(f'M3.4 20 Q2.6 {20 + n * .6} 6 {21 + n} Q9.4 {20 + n * .6} 8.6 20Z', 'url(#f)', O, .8)
        s += pa(f'M4.8 20.5 Q4.6 {20 + n * .4} 6 {20 + n * .65} Q7.4 {20 + n * .4} 7.2 20.5Z', '#fff6a0', None)
    if kind == 'boomer':  # two party rockets on the pack
        for x in (4.1, 7.9):
            s += pa(f'M{x - 1.5} 9 L{x - 1.5} 5.4 Q{x} 1.4 {x + 1.5} 5.4 L{x + 1.5} 9Z', '#fff', O, .7) + pa(f'M{x - 1.4} 5.4 Q{x} 1.8 {x + 1.4} 5.4Z', '#ff4f6d', None)
    s += rc(2.6, 8.5, 7, 12.5, 'url(#j)', 3.4, O, .9) + pa('M2.7 12.2 A3.4 3.6 0 0 1 9.5 12.2Z', '#ffd23f', O, .7) + pa(star(5.7, 16, 2), '#fff', None)
    if kind == 'grit':
        s += pa('M15.5 7 Q11 4.2 12.6 1.6 Q15.6 2 17 5 Q16.6 1.6 19.4 .9 Q21 3.6 19.4 7Z', 'url(#t)')
    if kind == 'zip':  # springy crest
        for x, y, c in ((10.6, 3.6, .8), (14, 1.5, .9), (18, 1, .9)):
            s += pa(f'M{x + 4} 8 Q{x + 1.4} 6 {x} {y}', 'none', O, 2.4) + pa(f'M{x + 4} 8 Q{x + 1.4} 6 {x} {y}', 'none', LOOKS[look][6], 1.2) + el(x, y + .3, 1.3, 1.3, '#ffe14d', 0, O, .7)
    for x in (15, 20.4):
        s += el(x, 26, 1.9, 1.1, '#ffab2e', 0, O, .7)
    rx, ry = {'boomer': (10.8, 10), 'zip': (9.4, 9.6)}.get(kind, (10.2, 9.8))
    s += el(18, 15.7, rx, ry, 'url(#b)', 0, O, 1)
    s += f'<clipPath id="k"><ellipse cx="18" cy="15.7" rx="{rx - .5}" ry="{ry - .5}"/></clipPath>'
    s += g(el(20.5, 23, 7, 5.2, LOOKS[look][5]) + (''.join(pa(star(x, y, 1.1), '#ffe9a0', None) for x, y in ((11, 21), (13.6, 23.4), (10.6, 11))) if look == 'grit_void' else ''), '', 'clip-path="url(#k)"')
    if kind != 'boomer':
        s += el(12.6, 9.6, 2.6, 1.2, '#fff', -38, x='opacity=".75"')
    s += pa('M25 17.6 Q26 22.2 28.2 20.8 Q29.4 19.6 27.6 16.6Z', '#ff6f9c', O, .7)
    s += pa('M23.6 14 Q28.5 12.4 31.4 15.4 Q28.4 18.6 23.8 18Z', '#ffb52e', O, .8) + pa('M24.4 16.2 Q28 16.8 30.6 15.5', 'none', '#e0791a', .5)
    s += eye(24.8, 10, 2.9, .8, .5) + eye(19.8, 10.4, 4.2, 1.1, .9)
    if kind == 'boomer':  # builder's helmet, pushed back
        a, b = HELMETS[look]
        s += pa('M7.6 11.2 Q8.4 3 16.6 2.6 Q24.4 2.6 26.4 7 Q16 5.6 7.6 11.2Z', a, O, .9) + pa('M6.6 11.8 Q15.6 5 27 7.4', 'none', O, 2.4) + pa('M6.6 11.8 Q15.6 5 27 7.4', 'none', b, 1.1)
        s += pa('M14.2 3 Q15 5 14.6 7.2 M18.6 2.6 Q19.8 4.6 19.6 6.4', 'none', b, .9) + el(11.6, 6, 1.8, .8, '#fff', -35, x='opacity=".8"')
    s += el(20.4, 17.6, 1.7, 1.1, '#ff9ec4', x='opacity=".9"')
    a = [42, 0, -42, 0][fr if fly else 1]
    cy = [13, 16.5, 19, 16.5][fr if fly else 1]
    s += g(pa(f'M17 {cy - 2.4} Q10 {cy - 4.6} 5.6 {cy - .4} Q7.4 {cy + .6} 8 {cy + 1} Q8.4 {cy + 2.2} 10 {cy + 2} Q11 {cy + 3.2} 13 {cy + 2.8} Q17.6 {cy + 3} 17 {cy - 2.4}Z', 'url(#w)', O, .8), f'rotate({a} 15 {cy})')
    return s


for look, c in LOOKS.items():
    d = rg('b', *c[:3]) + rg('w', c[3], c[4], c[2]) + lg('j', (0, '#ff8098'), (1, '#f0355c')) + lg('f', (0, '#ffe14d'), (1, '#ff7a1f')) + lg('t', (0, c[1]), (1, c[6]))
    sheet(look + '_fly', 32, 32, [bird(look, i, True) for i in range(4)], d)
    sheet(look + '_idle', 32, 32, [bird(look, 1, False)], d)


def gear(name, f):
    sheet('gear_' + name, 32, 32, [f(0), f(1)])


# worn around the belly, back and head so the face stays clear
gear('beam', lambda i: rc(10.5, 1.4, 8, 3.4, '#58c9ff', 1.2, O, .7) + rc(17.4, .8, 2.4, 4.6, '#ffe14d', 1, O, .7) + el(21, 3.1, 1.2 + i * .5, 1.2 + i * .5, '#eaffff'))
gear('rockets', lambda i: pa('M8 6.4 L13.4 6.4 Q16.4 4.6 13.4 2.8 L8 2.8Z', '#fff', O, .7) + pa('M13.2 6.2 Q16 4.6 13.2 3Z', '#ff4f6d', None) + pa(star(7, 4.6, 1.6 + i * .6), '#ffe14d', None))
gear('lightning', lambda i: pa('M12 5 Q10 5 10.6 3.4 Q11 1.6 13 2.2 Q14.4 .4 16.6 1.8 Q19 1.4 18.8 3.4 Q19 5 17 5Z', '#fff', O, .7) + pa('M15 4.4 L13.4 7 L15 7 L14 9.4 L17 6.2 L15.4 6.2 L16.4 4.4Z', ['#ffe14d', '#fff6a0'][i], O, .5))
gear('well', lambda i: el(5, 5, 3.6, 3.6, '#8a5cf0', 0, O, .7) + g(pa('M5 5 m0 -2.2 a2.2 2.2 0 1 1 -2 3 a1.4 1.4 0 0 1 2 -1.4', 'none', '#ffd6f5', .8), f'rotate({i * 90} 5 5)'))
gear('ring', lambda i: pa('M10 21 Q18 26.4 27 19.6', 'none', O, 2.2) + pa('M10 21 Q18 26.4 27 19.6', 'none', ['#ff8fc0', '#ffc4de'][i], 1.1))
gear('shield', lambda i: el(20.6, 22.4, 2.5 + i * .3, 2.5 + i * .3, '#9beeff', 0, O, .7) + el(19.8, 21.5, .8, .6, '#fff'))
gear('bouncer', lambda i: el(14.6, 25, 2.5, 2.5 - i * .3, '#4fe08a', 0, O, .7) + pa('M12.4 24.4 Q14.6 26 16.8 24.4', 'none', '#fff', .7))
gear('mines', lambda i: el(20, 26, 2.2, 2.6, '#b06cf5', 0, O, .7) + pa(star(20, 26.2, 1.4), ['#ffe14d', '#fff6a0'][i], None))
gear('screech', lambda i: pa('M23 20.6 L29 17.8 L29 24.8 L23 22.8Z', '#ffd23f', O, .7) + rc(21.4, 20.4, 2, 2.6, '#ff4f6d', .7, O, .6) + (pa('M30.4 19.6 Q31.6 21.2 30.4 23', 'none', '#fff', .7) if i else ''))
