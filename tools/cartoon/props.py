"""Effects, obstacles, pickups, HUD bits, the tutorial and the backgrounds."""
import random
from lib import *

W_ = '#fff'
C5 = ('#ffd23f', '#58c9ff', '#ff6fa5', '#4fe0b0', '#ffd23f')


# --- effects ---------------------------------------------------------------
def cloud_boom(size, name):
    k, m, out = size / 32, size / 2, []
    for i in range(7):
        s = ''
        if i < 4:
            r = [5, 9, 11, 12][i] * k
            s += pa(scallop(m, m, r * .92, 8, r * .42), W_, '#ffb3d1', .8 * k)
            if i:
                s += pa(star(m, m, r * .72), '#ffd23f', '#ff9f2e', .9 * k)
        else:
            for a in range(5):
                q, r = a * 1.257 + .4, (10 + i) * k * .8
                s += el(m + r * math.cos(q), m + r * math.sin(q), (7 - i) * k, (7 - i) * k, W_)
        if i >= 2:
            for a, c in enumerate(C5):
                q, r = a * 1.257 + .7, (9 + i) * k
                s += pa(star(m + r * math.cos(q), m + r * math.sin(q), 2.4 * k), c, None)
        out.append(s)
    sheet(name, size, size, out, res=5 if size < 40 else 4.5)


cloud_boom(32, 'explosion')
cloud_boom(64, 'explosion_big')
sheet('afterburn_fire', 16, 16, [pa(f'M1 15 Q{1 + i} {9 - i} {4 + i * .5} {8 + (i % 2) * 2} Q6 11 {7.5 + (i % 2)} {4 + i} Q10 10 {11 + (i % 2)} {7 + i} Q15 10 15 15Z', '#ff9a2e', O, .8) + pa(f'M4 14.6 Q6 11 {7.6 + (i % 2)} {8.4 + i * .6} Q10.4 12 11.6 14.6Z', '#ffe14d', None) for i in range(4)])
sheet('beam_cap', 12, 12, [el(6, 6, 5.4 - i * .5, 5.4 - i * .5, '#58c9ff', 0, W_, .8) + el(6, 6, 3.2 + i * .5, 3.2 + i * .5, W_) for i in (0, 1)])
RB = ('#ff5d8f', '#ffb52e', '#ffe14d', '#4fe0b0', '#58a8ff', '#b06cf5')
sheet('beam_segment', 8, 12, [''.join(rc(-.2, i * 2, 8.4, 2.05, RB[i]) for i in range(6)) + rc(-.2, 4.7 - j * .4, 8.4, 2.6 + j * .8, W_, 0, None, 0, 'opacity=".85"') for j in (0, 1)])
sheet('bullet_player', 10, 6, [el(5, 3, 4, 2.1, '#ffe14d', 0, O, .8) + el(5.6 + i * .6, 2.3, 1.8, .6, W_) for i in (0, 1)], res=8)
sheet('bullet_enemy', 10, 10, [el(5, 5, 4 - i * .2, 4 - i * .2, '#ff3b5c', 0, O, .8) + el(3.8, 3.7, 1.3, 1, W_, -30) for i in (0, 1)], res=8)
sheet('bullet_parryable', 16, 16, [el(8, 8, 7.2, 7.2, ['#ffe14d', '#fff6a0', W_, '#fff6a0'][i], 0, O, .7) + el(8, 8, 5.4, 5.4, '#ff6fc0', 0, O, .6) + pa(star(8, 8.3, 3.4, rot=-90 + i * 18), W_, None) for i in range(4)], res=8)
sheet('feather', 10, 10, [g(pa('M2 8.6 Q2 3 8.4 1.4 Q8.6 7 3.4 7.6Z', '#bff0ff', O, .7) + pa('M1.6 9 L6 4.4', 'none', O, .6), f'rotate({i * 35 - 40} 5 5)') for i in range(4)])
sheet('gem_gold', 10, 10, [g(pa(star(5, 5.4, 4.3), '#ffd23f', O, .8) + el(4.1, 4.4, .9, .6, W_, -30), f'rotate({i * 12 - 6} 5 5)') for i in (0, 1)], res=8)
sheet('gem_xp', 10, 10, [pa('M5 .9 L8.6 5 L5 9.1 L1.4 5Z', '#3fe08a', '#0d6b52', .8) + pa('M5 2.2 L3 5 L5 5Z', '#d2ffe3', None) + (pa(star(7.4, 2.6, 1.6, 4, .3), W_, None) if i else '') for i in (0, 1)], res=8)


def well(i):  # a lollipop swirl
    s = el(24, 24, 22, 22, '#b06cf5', x='opacity=".28"')
    for a in range(4):
        q = a * 90 + i * 22
        s += g(pa('M24 24 Q32 14 24 5 Q12 4 5 12', 'none', ('#ff8fd0', W_, '#8a5cf0', '#ffd6f5')[a], 3.4, 'opacity=".9"'), f'rotate({q} 24 24)')
    return s + el(24, 24, 6, 6, '#4a2a9c', 0, '#ffd6f5', 1.4) + el(22.4, 22.2, 1.6, 1.2, W_)


sheet('gravity_well', 48, 48, [well(i) for i in range(4)])
sheet('hammer_smear', 48, 48, [pa(arc(24, 24, 20, a0, a1), 'none', '#ffe14d', w + 1.4, 'opacity=".55"') + pa(arc(24, 24, 20, a0, a1), 'none', W_, w) for a0, a1, w in ((-120, -60, 4.4), (-110, 5, 5), (-30, 55, 2.4))])
sheet('hit_spark', 16, 16, [pa(star(8, 8, [3, 6.4, 7, 5][i], 6, [.6, .45, .35, .25][i], i * 14), [W_, '#fff3a8', '#ffe14d', '#ffb52e'][i], None) for i in range(4)])
sheet('mine', 12, 12, [el(6, 6.8, 4.2, 4.7, '#b06cf5', 0, O, .8) + pa(star(6, 7.2, 2.7), ['#ffe14d', W_][i], None) + el(4.4, 4.2, 1, .7, W_, -30) + pa('M6 2 L6 .8', 'none', O, .9) for i in (0, 1)], res=8)
sheet('muzzle_flash', 16, 16, [pa(star([5, 7, 5][i], 8, [4, 7, 3.4][i], 7, .5, i * 10), '#ffe14d', '#ff9f2e', .8) + el([5, 7, 5][i], 8, [1.6, 2.6, 1.2][i], [1.6, 2.6, 1.2][i], W_) for i in range(3)])


def aura(i):
    s = ''
    for j, c in enumerate(('#ff6fa5', '#ffe14d', '#4fe0b0')):
        s += pa(star(24, 24, 23 - j * 2.2, 14, .84, i * 6.4 + j * 5), 'none', c, 1.7)
    return s + ''.join(pa(star(24 + 20 * math.cos(a * 1.571 + i * .4), 24 + 20 * math.sin(a * 1.571 + i * .4), 2.4), W_, None) for a in range(4))


sheet('overdrive_aura', 48, 48, [aura(i) for i in range(4)])
sheet('parry_flash', 24, 24, [pa(star(12, 12, [4, 11, 11, 7][i], 4, [.5, .3, .18, .14][i]), [W_, W_, '#ffe14d', '#ffb52e'][i], None) + (pa(star(12, 12, 6, 4, .3, -45), '#ff8fd0', None) if i in (1, 2) else '') for i in range(4)])
sheet('rocket', 14, 8, [pa(f'M3 4 L{.4 + i} 2.4 L{1.4 - i} 4 L{.4 + i} 5.6Z', '#ffb52e', None) + pa('M2.6 1.6 L4.6 2.4 L4.6 5.6 L2.6 6.4Z', '#58c9ff', O, .7) + pa('M4 2 L9.4 2 Q13.2 3 13.2 4 Q13.2 5 9.4 6 L4 6Z', W_, O, .8) + pa('M9.6 2.3 Q12.8 3.2 12.8 4 Q12.8 4.8 9.6 5.7Z', '#ff4f6d', None) + pa(star(6.6, 4.1, 1.5), '#ffd23f', None) for i in (0, 1)], res=8)
sheet('screech', 32, 32, [''.join(pa(arc(4, 16, r + i * 3, -42, 42), 'none', c, 2.2) for r, c in ((7, W_), (13, '#ffe14d'), (19, '#ff8fd0'))) + pa(f'M{18 + i * 3} 7 L{18 + i * 3} 2.6 L{21 + i * 3} 1.8', 'none', W_, 1.2) + el(17 + i * 3, 7.2, 1.5, 1.2, W_) for i in range(3)])
sheet('shield_bubble', 48, 48, [el(24, 24, 22, 22, '#9beeff', x='opacity=".22"') + el(24, 24, 22, 22, 'none', 0, '#7fe6ff', 2) + pa(arc(24, 24, 17.6, 190 + i * 4, 245 + i * 4), 'none', W_, 3) + el(33, 35, 2, 1.4, W_, -40, x='opacity=".8"') + pa(arc(24, 24, 22, 20, 80), 'none', '#ffc4f0', 1.6) for i in (0, 1)])
sheet('shockwave', 48, 48, [el(24, 24, r, r, 'none', 0, c, w) for r, c, w in ((5, W_, 5), (11, '#fff3a8', 4), (16, '#ffe14d', 3.2), (20, '#ff8fd0', 2), (22.6, '#b06cf5', 1))])
sheet('smoke_puff', 10, 10, [pa(scallop(5, 5, [2, 2.8, 3, 2.4][i], 5, [1.4, 1.9, 2, 1.6][i], i * 20), W_, None, 0, f'opacity="{[1, .9, .7, .35][i]}"') for i in range(4)])

# --- obstacles: candy stripes always mean "don't touch" ----------------------
SHADE = '<linearGradient id="c"><stop offset="0" stop-color="#7a2a8c" stop-opacity=".25"/><stop offset=".22" stop-color="#fff" stop-opacity=".45"/><stop offset=".5" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#7a2a8c" stop-opacity=".45"/></linearGradient>'


def candy(name, w, a, b, tips):
    s = rc(0, 0, w, 16, b) + ''.join(pa(f'M0 {y} L{w} {y - w} L{w} {y - w + 8} L0 {y + 8}Z', a, None) for y in range(0, 64, 16))
    s += rc(0, 0, w, 16, 'url(#c)') + rc(0, 0, .9, 16, O) + rc(w - .9, 0, .9, 16, O)
    sheet(name + '_tile', w, 16, [s], SHADE)
    n = round(w / 6.5)
    t, st = '', w / n
    for i in range(n):
        x = st * (i + .5)
        t += pa(f'M{x - st * .45} 8.6 Q{x - st * .25} 1 {x} 1 Q{x + st * .25} 1 {x + st * .45} 8.6Z', tips[i % len(tips)], O, .8) + pa(f'M{x - .9} 5.6 Q{x - .7} 3.6 {x - .2} 2.9', 'none', W_, .7)
    sheet(name + '_spikes_up', w, 8, [t])
    sheet(name + '_spikes_down', w, 8, [g(t, 'translate(0 8) scale(1 -1)')])


TIPS = ('#ffd23f', '#4fe0b0', '#58c9ff')
candy('pillar', 26, '#ff6fa5', '#ffffff', TIPS + ('#ffd23f',))
candy('pillar_slider', 26, '#9a6cf5', '#ffffff', ('#ffd23f', '#ff8fc0'))
candy('crusher', 24, '#ff8a2e', '#fff3c4', ('#ff4f6d', '#ffd23f'))
candy('stomper', 30, '#22b58a', '#f0fff6', ('#ff4f6d', '#ffd23f'))
for n, w, c in (('crusher', 28, '#ff4f6d'), ('stomper', 34, '#ff4f6d')):
    sheet(n + '_face_plate', w, 4, [rc(.4, .4, w - .8, 3.2, c, 1.4, O, .8) + rc(2, 1, w - 4, .8, W_, .4, None, 0, 'opacity=".6"')])
sheet('tunnel_wall_tile', 16, 16, [rc(0, 0, 16, 16, '#ffe0ee') + pa('M0 0 L16 -16 L16 -8 L0 8Z M0 16 L16 0 L16 8 L0 24Z', '#e8508c', None) + rc(0, 0, 16, 16, 'url(#c)') + rc(0, 0, .7, 16, O) + rc(15.3, 0, .7, 16, O)], SHADE)
sheet('chain_link', 6, 6, [el(3, 3, 2, 2, '#ffd23f', 0, O, .8)], res=8)


def saw(i):  # a peppermint with pointy edges
    s = pa(star(16, 16, 15.2, 12, .78, i * 15), '#ffd23f', O, 1) + el(16, 16, 11.4, 11.4, W_, 0, O, .9)
    for a in range(6):
        s += g(pa('M16 16 Q20.6 12 18.6 5 Q22.4 5.4 25 9 Q23 14 16 16Z', '#ff3b5c', None), f'rotate({a * 60 + i * 8} 16 16)')
    return s + el(16, 16, 2.8, 2.8, W_, 0, O, .9)


sheet('saw_blade', 32, 32, [saw(0), saw(1)])
sheet('saw_hub', 10, 10, [el(5, 5, 4.4, 4.4, '#8a5cf0', 0, O, .9) + el(5, 5, 1.8, 1.8, '#ffd23f')])
sheet('zapper_node', 12, 12, [el(6, 6, 4.8, 4.8, '#8a5cf0', 0, O, .9) + el(6, 6, 2.7, 2.7, c) + el(4.4, 3.9, 1, .6, W_, -30) for c in ('#ffd23f', '#fff6a0')])
sheet('zapper_beam_on', 8, 8, [''.join(rc(-.1, 1 + i, 8.2, 1.04, c) for i, c in enumerate(('#ff3b7c', '#ffb52e', W_, W_, '#4fe0b0', '#5a8cff'))) for j in (0, 1)])
sheet('zapper_beam_off', 8, 8, [rc(1, 3.2, 4, 1.6, c, .8, O, .3) for c in ('#ff9dc4', W_)])

# --- pickups and HUD ---------------------------------------------------------
sheet('bouncer_shot', 8, 8, [el(4, 4, 3.3, 3.3, '#4fe08a', 0, O, .7) + g(pa('M1.2 3.4 Q4 5.4 6.8 3.4', 'none', W_, .9), f'rotate({i * 70} 4 4)') for i in (0, 1)], res=8)
sheet('chest', 20, 16, [rc(2.4, 6, 15.2, 9.2, '#ff5d8f', 1.4, O, .9) + rc(1.4, 4 - i * .6, 17.2, 4, '#ff8fb8', 1.2, O, .9) + rc(8.6, 4 - i * .6, 2.8, 11, '#ffe14d', 0, O, .6) + pa(f'M10 {4 - i * .6} Q4 {4.4 - i * .6} 5 {1.4 - i * .6} Q8 {-.4 - i * .3} 10 {4 - i * .6} Q12 {-.4 - i * .3} 15 {1.4 - i * .6} Q16 {4.4 - i * .6} 10 {4 - i * .6}Z', '#ffe14d', O, .8) for i in (0, 1)])
sheet('feather_icon', 9, 9, [pa('M1.8 7.8 Q1.6 2.6 7.8 1 Q8 6.4 3 6.9Z', '#ffe14d', O, .8) + pa('M1.2 8.4 L5.6 3.8', 'none', O, .6)], res=10)
for n, a, b in (('cyan', '#58c9ff', '#c4f0ff'), ('gold', '#ffd23f', '#fff6c0'), ('pink', '#ff6fa5', '#ffd3e2'), ('white', W_, '#e6e0ff')):
    sheet('gate_strip_' + n, 8, 16, [rc(0, 0, 8, 16, a) + rc(1.6, 0, 1.8, 16, b) + rc(0, 0, .7, 16, O) + rc(7.3, 0, .7, 16, O)])
H = 'M4.5 7.7 C-.6 4.2 .1 .5 2.5 .5 C3.8 .5 4.5 1.5 4.5 1.9 C4.5 1.5 5.2 .5 6.5 .5 C8.9 .5 9.6 4.2 4.5 7.7Z'
for n, f in (('full', rc(0, 0, 9, 8, '#ff4f7d', 0, None, 0, 'clip-path="url(#h)"')), ('half', rc(0, 0, 4.5, 8, '#ff4f7d', 0, None, 0, 'clip-path="url(#h)"')), ('empty', '')):
    sheet('heart_' + n, 9, 8, [pa(H, '#7d62cf', None) + f + (el(2.4, 2.1, .9, .6, W_, -30) if f else '')], f'<clipPath id="h"><path d="{H}"/></clipPath>', res=10)
sheet('homer_ring', 48, 48, [el(24, 24, r, r, 'none', 0, c, w) + ''.join(pa(star(24 + r * math.cos(a * 1.257 + i * .3), 24 + r * math.sin(a * 1.257 + i * .3), 2.6 - i * .3), W_, None) for a in range(5)) for i, (r, c, w) in enumerate(((10, '#ff8fc0', 2.6), (15, '#ff9dcb', 2.4), (19, '#c08cf8', 1.8), (22, '#8a5cf0', 1)))])
sheet('nuke', 16, 16, [pa('M9.4 3.6 Q10.4 1 13 1.4', 'none', O, .9) + pa(star(13.2, 1.8, 1.7), c, None) + rc(6.6, 2.6, 3.6, 2.6, '#b49cff', .8, O) + el(8, 9.6, 5.9, 5.7, 'url(#n)', 0, O, .9) + pa(star(8, 9.9, 3.7), '#ffd23f', None) for c in ('#ff8a1f', '#ffe14d')], rg('n', '#a98bff', '#6a4ae0', '#4a2cb8'))

# --- tutorial: a bright toy factory --------------------------------------------
for n, a, b in (('passed', '#4fe08a', '#c4ffd8'), ('unpassed', '#ffb52e', '#fff0a8')):
    ring = lambda i: el(24, 24, 10, 20, 'none', 0, O, 5) + el(24, 24, 10, 20, 'none', 0, a, 3.2) + pa('M15 16 Q16.6 8 21 5.6', 'none', b, 1.2) + (pa('M19.6 24 L23 27.6 L29 20.4', 'none', W_, 2.4) if n == 'passed' else pa(star(24, 4.4, 2.6 + i * .6), W_, None))
    sheet('hoop_' + n, 48, 48, [ring(0), ring(1)])
sheet('panel_9slice', 24, 24, [rc(.6, .6, 22.8, 22.8, '#5a3fbf', 5, '#ffd23f', 1.2)], res=8)
sheet('conveyor_tile', 16, 28, [rc(0, 0, 16, 28, '#7d62cf') + rc(0, 0, 16, 2.4, '#ffd23f') + rc(0, 2.4, 16, .8, O) + rc(0, 19, 16, 9, '#5a3fbf') + g(el(8, 11, 4.6, 4.6, '#ff8fc0', 0, O, .9) + pa('M8 6.8 L8 15.2 M3.8 11 L12.2 11', 'none', W_, 1.1), f'rotate({i * 22.5} 8 11)') for i in range(4)])


def tile(f, w=240):
    """Backgrounds scroll and wrap, so anything drawn near an edge is drawn on both."""
    return f + g(f, f'translate({w} 0)') + g(f, f'translate({-w} 0)')


BG = 4.5
fac = rc(0, 0, 240, 428, 'url(#s)')
for i in range(4):
    x = 12 + i * 60
    fac += rc(x, 66, 36, 58, '#fff', 18) + rc(x + 3, 69, 30, 52, '#a8e6ff', 15) + el(x + 13, 96, 8, 4, W_) + el(x + 21, 99, 7, 3.6, W_) + rc(x + 17, 69, 2, 52, W_) + pa(f'M{x} 128 L{x - 14} 250 L{x + 22} 250 L{x + 36} 128Z', W_, None, 0, 'opacity=".25"')
fac += ''.join(el(x, y, 2, 2, '#ffcfe4') for y in range(270, 400, 22) for x in range(8 + (y // 22 % 2) * 10, 240, 20))
sheet('bg_factory_far', 240, 428, [fac], lg('s', (.1, '#fff6e6'), (.6, '#ffeef6'), (1, '#ffe0ee')), res=BG)
mid = rc(0, 150, 240, 7, '#ffb8d6') + rc(0, 150, 240, 2, W_, 0, None, 0, 'opacity=".7"') + rc(0, 282, 240, 7, '#a8dcff') + rc(0, 282, 240, 2, W_, 0, None, 0, 'opacity=".7"')
for i, c in enumerate(('#ffe08a', '#b8f0cf', '#d9c4ff')):
    x = 20 + i * 80
    mid += rc(x, 48, 10, 360, c) + rc(x + 6.6, 48, 3.4, 360, '#7a2a8c', 0, None, 0, 'opacity=".1"') + rc(x - 3, 146, 16, 15, c, 4) + rc(x - 3, 278, 16, 15, c, 4)
    mid += el(x + 42, 200, 13, 13, c) + el(x + 42, 200, 7, 7, '#fff6fb') + ''.join(g(rc(x + 39.4, 184, 5.2, 7, c, 1.5), f'rotate({a * 45} {x + 42} 200)') for a in range(8))
sheet('bg_factory_mid', 240, 428, [mid], res=BG)
near = rc(0, 394, 240, 40, '#b49cff') + ''.join(pa(f'M{x} 394 L{x + 8} 394 L{x + 2} 400 L{x - 6} 400Z', '#ffd23f', None) for x in range(0, 256, 16))
for x, c in ((30, '#ff8fb8'), (110, '#6fd0ff'), (190, '#7fe0a8')):
    near += rc(x, 372, 26, 22, c, 3) + rc(x + 11, 372, 4, 22, W_, 0, None, 0, 'opacity=".7"') + rc(x, 380, 26, 4, W_, 0, None, 0, 'opacity=".7"')
sheet('bg_factory_near', 240, 428, [near], res=BG)


# --- map 1 sky: sunrise over the toy spires ----------------------------------------
def cl(x, y, k, o=.95):
    return g('<path d="M-22 8 a8 8 0 0 1 2 -15 a10 10 0 0 1 18 -5 a9 9 0 0 1 15 4 a8 8 0 0 1 7 16 Z" fill="#fff"/><path d="M-22 8 a8 8 0 0 1 -5 -5 q24 6 53 -1 a8 8 0 0 1 -6 6Z" fill="#ead6ff"/>', f'translate({x} {y}) scale({k})', f'opacity="{o}"')


far = '<circle cx="172" cy="86" r="42" fill="url(#g)"/><circle cx="172" cy="86" r="17" fill="url(#u)"/>' + el(166, 84, 1.7, 2.5, '#8a4a1f') + el(178, 84, 1.7, 2.5, '#8a4a1f') + pa('M167 89.5 Q172 96 177 89.5Z', '#c9562b', '#8a4a1f', .8) + el(162, 90, 2.4, 1.5, '#ff9d6b') + el(182, 90, 2.4, 1.5, '#ff9d6b')
far += cl(44, 100, .8) + cl(105, 150, .6) + cl(205, 175, .85) + cl(60, 215, .65, .8) + cl(150, 245, .6, .8)
sheet('bg_stage1_far', 240, 428, [rc(0, 0, 240, 428, 'url(#s)') + tile(far)], lg('s', (.11, '#8f8bff'), (.28, '#b79bff'), (.47, '#f0a6ee'), (.66, '#ffc1cf'), (.82, '#ffe0b8'), (1, '#fff0c9')) + '<radialGradient id="g"><stop offset=".3" stop-color="#fff3b0" stop-opacity=".9"/><stop offset="1" stop-color="#ffd9b0" stop-opacity="0"/></radialGradient>' + rg('u', '#fff3a0', '#ffd94d', '#ffb52e'), res=BG)


def tower(x, w, t, a, b, r, rd):
    s = rc(x, t, w, 300, a) + rc(x + w * .68, t, w * .32, 300, b)
    f, y = x + w / 2, t - w * 1.25
    s += rc(f - .4, y - 9, .9, 10, '#9a78d8') + pa(f'M{f + .4} {y - 9} q3 -1 6 1.6 q-3 1 -6 2.6Z', '#fff0a0', None)
    s += pa(f'M{x - 3} {t + 1} Q{f - 1} {t - w * .5} {f} {y} Q{f + 1} {t - w * .5} {x + w + 3} {t + 1} Q{f} {t + 4} {x - 3} {t + 1}Z', r, None)
    s += pa(f'M{f} {y} Q{f + 1} {t - w * .5} {x + w + 3} {t + 1} Q{f + 4} {t + 3} {f + 3} {t + 2.4} Q{f + 4} {t - w * .4} {f} {y}Z', rd, None)
    return s + ''.join(rc(x + w * .3, t + 11 + k * 26, w * .24, 7, '#fff0b0', w * .12) for k in range(4))


P1, P2, P3 = ('#d9b3f5', '#c79cec', '#ff9cc6', '#ee82b4'), ('#bfc0fb', '#aaa9f2', '#a08cf5', '#8b76e6'), ('#f8bfe0', '#eda9d2', '#8fc7ff', '#78b1f2')


def curve(f):
    return 'M-1 428 ' + ' '.join(f'L{x} {f(x):.2f}' for x in range(-1, 242, 2)) + ' L241 428Z'


hill = lambda x: 330 - 14 * math.sin(x / 240 * 4 * math.pi + .6) - 8.4 * math.sin(x / 240 * 6 * math.pi)
sheet('bg_stage1_mid', 240, 428, [tower(8, 18, 240, *P2) + tower(40, 16, 215, *P1) + tower(82, 20, 200, *P3) + tower(124, 15, 250, *P1) + tower(160, 18, 262, *P2) + tower(198, 18, 236, *P3) + pa(curve(hill), 'url(#h)', None)], lg('h', (0, '#bdaaf6'), (1, '#9a86e4')), res=BG)
h2 = lambda x: 374 - 9 * math.sin(x / 240 * 4 * math.pi) - 4 * math.sin(x / 240 * 8 * math.pi + 1)
rn, fl = random.Random(3), ''
for i in range(16):
    x = rn.randrange(6, 234)
    y, c = h2(x) + rn.randrange(8, 22), rn.choice(('#fff', '#ffb3d9', '#fff06b'))
    fl += ''.join(el(x + 1.4 * math.cos(a * 1.257), y + 1.4 * math.sin(a * 1.257), 1, 1, c) for a in range(5)) + el(x, y, .8, .8, '#ffb52e')
sheet('bg_stage1_near', 240, 428, [pa(curve(h2), 'url(#n)', None) + pa(curve(lambda x: h2(x) + 18 + 3 * math.sin(x / 240 * 6 * math.pi)), '#46b982', None) + fl], lg('n', (0, '#9bea8c'), (.3, '#5fcf86'), (1, '#4fc084')), res=BG)

# --- drawn by code: particles and the swinging hammer (points right) ---------------
sheet('dot', 8, 8, [el(4, 4, 3.8, 3.8, W_)])
sheet('hammer_head', 18, 20, [rc(4, 1.4, 10, 17.2, '#ff5d8f', 3, O, 1) + rc(4.6, 5, 8.8, 2, '#ffd23f') + rc(4.6, 13, 8.8, 2, '#ffd23f') + rc(5.6, 2.8, 1.8, 14.4, W_, .9, None, 0, 'opacity=".5"')])
