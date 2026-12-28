"""The 38 power-up icons (16x16 tile; evolutions get a gold rim)."""
from lib import *

W_ = '#fff'
Y, R, B, G_, P, PK, OR = '#ffe14d', '#ff4f6d', '#58c9ff', '#4fe08a', '#b06cf5', '#ff8fc0', '#ff9a2e'


def hammer(c, extra=''):
    return g(rc(7, 6, 2, 8.4, '#ffb52e', 1, O, .7) + rc(3.6, 2.6, 8.8, 4.7, c, 1.6, O, .8) + rc(4.8, 3.4, 2.4, .9, W_, .4, None, 0, 'opacity=".7"'), 'rotate(38 8 8)') + extra


def flame(x, y, k=1.):
    return g(pa('M-4 4 Q-5 -1 -1.6 -3 Q-1.6 -1 0 -5 Q3 -2 2.6 -.6 Q4 -1.4 4 -2.4 Q5 2 3.6 4Z', OR, O, .8 / k) + pa('M-1.8 3.8 Q-2 1 0 -1 Q2.4 1.4 1.8 3.8Z', Y, None), f'translate({x} {y}) scale({k})')


def heart(x, y, k, c=R):
    return g(pa('M0 3.6 C-5 .4 -4 -3.4 -1.9 -3.4 C-.7 -3.4 0 -2.4 0 -2 C0 -2.4 .7 -3.4 1.9 -3.4 C4 -3.4 5 .4 0 3.6Z', c, O, .8 / k) + el(-1.8, -1.6, .8, .5, W_, -30), f'translate({x} {y}) scale({k})')


def bolt(x, y, k=1.):
    return g(pa('M1 -5 L-3 .6 L-.4 .6 L-1.4 5 L3.2 -1.2 L.6 -1.2 L2.4 -5Z', Y, O, .8 / k), f'translate({x} {y}) scale({k})')


def dart(x, y, c=Y, l=3.6):
    return el(x, y, l, 1.4, c, 0, O, .7) + el(x + l * .3, y - .4, l * .4, .4, W_)


def rocket(x, y, k=1.):
    return g(pa('M-5 0 L-7 -1.4 L-6 0 L-7 1.4Z', Y, None) + pa('M-5 -2 L2 -2 Q5.6 -1 5.6 0 Q5.6 1 2 2 L-5 2Z', W_, O, .8 / k) + pa('M2 -1.7 Q5.2 -.8 5.2 0 Q5.2 .8 2 1.7Z', R, None) + pa(star(-1.4, .1, 1.5), Y, None), f'translate({x} {y}) scale({k})')


def ball(x, y, r, c):
    return el(x, y, r, r, c, 0, O, .8) + el(x - r * .3, y - r * .4, r * .3, r * .2, W_, -30)


def egg(x, y, k=1.):
    return g(el(0, 0, 2.7, 3.1, P, 0, O, .8 / k) + pa(star(0, .2, 1.8), Y, None), f'translate({x} {y}) scale({k})')


def feather(c):
    return pa('M3.6 12.6 Q3.2 5 12.4 2.8 Q12.6 10.6 5.2 11.2Z', c, O, .8) + pa('M2.8 13.4 L9 6.8', 'none', O, .7)


def swirl(c, d):
    return el(8, 8, 5.2, 5.2, c, 0, O, .8) + pa('M8 8 Q9.6 6 8 4.6 Q4.8 4.6 4.6 8 Q5 11.6 8.4 11.6 Q11.4 11 11.4 8', 'none', d, 1.2)


def shine(x, y, r=1.8):
    return pa(star(x, y, r, 4, .32), W_, None)


ICONS = {
    'afterburner': flame(8, 8.6, 1.15),
    'beamer': rc(5, 5.6, 9.6, 1.6, R) + rc(5, 7.2, 9.6, 1.6, Y) + rc(5, 8.8, 9.6, 1.6, B) + ball(4.8, 8, 2.8, W_),
    'big_hammer': g(hammer(G_), 'translate(-.9 -.9) scale(1.12)') + shine(3.4, 4),
    'blood_feathers': feather(PK) + heart(11, 11, .8),
    'bubble_shield': el(8, 8, 5.6, 5.6, '#9beeff', 0, W_, 1.1, 'fill-opacity=".45"') + pa(arc(8, 8, 3.8, 190, 250), 'none', W_, 1.2) + ball(9, 9, 1.7, Y),
    'chain_lightning': bolt(8, 8, 1.1),
    'combo_fuel': rc(4, 4.6, 8, 8.8, R, 1.6, O) + rc(6, 2.4, 4, 2.4, Y, .6, O, .7) + pa(star(8, 9.2, 2.7), Y, None),
    'gravity_bouncer': ball(8, 4.6, 2.5, G_) + ball(4.6, 10.8, 2.3, G_) + ball(11.4, 10.8, 2.3, G_),
    'gravity_well': swirl(P, '#ffd6f5'),
    'heavy_hammer': hammer(B),
    'heavy_rounds': ball(8, 8, 4.6, '#9fb4e8'),
    'homer_ring': el(8, 8, 5, 5, 'none', 0, O, 3) + el(8, 8, 5, 5, 'none', 0, PK, 1.7) + pa(star(8, 8, 2.2), W_, None),
    'hot_hammer': hammer(R, g(flame(0, 0, .55), 'translate(12.4 3.8)')),
    'infinite_damage': pa('M3 11 L10.6 3.4 L12.8 5.6 L5.2 13.2 L2.4 13.8Z', Y, O, .8) + pa('M9.4 4.6 L11.6 6.8', 'none', O, .7) + pa('M10.6 3.4 L12 2.2 L14 4.2 L12.8 5.6Z', PK, O, .8) + shine(4.4, 5),
    'infinite_hammer': hammer('#dfe6ff', shine(12.4, 11.6, 2.2)),
    'lucky_feather': feather(G_) + shine(12.4, 11.4, 2),
    'magnet': pa('M3.4 4 L3.4 8 A4.6 4.6 0 0 0 12.6 8 L12.6 4 L9.6 4 L9.6 8 A1.6 1.6 0 0 1 6.4 8 L6.4 4Z', R, O, .8) + rc(3.4, 3, 3, 2, W_, 0, O, .6) + rc(9.6, 3, 3, 2, W_, 0, O, .6),
    'mine_trail': egg(5.4, 10.2, 1) + egg(10.6, 6, 1),
    'overclock': el(8, 8.4, 5, 5, W_, 0, O, 1) + pa('M8 5 L8 8.4 L10.4 9.8', 'none', R, 1.2) + rc(7, 1.8, 2, 1.8, Y, .5, O, .6),
    'patch_up': heart(8, 8.2, 1.4) + pa('M8 5.8 L8 10 M5.9 7.9 L10.1 7.9', 'none', W_, 1.4),
    'piercing': pa('M3 13 L11 5', 'none', O, 2.6) + pa('M3 13 L11 5', 'none', B, 1.2) + pa('M13.6 2.4 L12.4 7 L9 3.6Z', Y, O, .8),
    'rapid_fire': dart(7, 4.6) + dart(9.4, 8) + dart(7, 11.4),
    'rocket_pod': rocket(8.4, 5.4, .9) + rocket(8.4, 10.8, .9),
    'screech': pa('M3 6.6 L8 3.6 L8 12.4 L3 9.4Z', Y, O, .8) + pa('M10 5.8 Q11.6 8 10 10.2 M12 4.4 Q14.4 8 12 11.6', 'none', W_, 1.1),
    'second_wind': heart(8, 9.6, 1.05, PK) + pa('M4 4.4 Q8 .8 11.4 4 M11.8 1.8 L11.6 4.4 L9 4.2', 'none', W_, 1.1),
    'tailwind': pa('M2.6 5.4 L10 5.4 Q12.4 5 11.4 3.2 Q10 2.4 9.4 3.8 M2.6 8.2 L13.4 8.2 M2.6 11 L9.4 11 Q11.6 11.4 10.6 13 Q9.2 13.6 8.8 12.4', 'none', W_, 1.2),
    'twin_shot': dart(8, 5.6, Y, 4.4) + dart(8, 10.4, Y, 4.4),
    'volatile': pa(star(8, 8, 5.8, 9, .68), OR, O, .8) + pa(star(8, 8, 3.2, 9, .7), Y, None),
}
EVOS = {
    'black_hole': swirl('#4a2a9c', PK) + el(8, 8, 1.8, 1.8, '#1c0f40'),
    'bullet_storm': ''.join(dart(x, y, Y, 2.5) for x, y in ((5.4, 4), (10.6, 5.6), (5.4, 8), (10.6, 10), (5.4, 12))),
    'death_ray': ''.join(rc(3, 3.4 + i * 1.55, 11, 1.6, c) for i, c in enumerate((R, OR, Y, G_, B, P))) + ball(4.6, 8, 3.1, W_),
    'doom_hammer': el(8, 8, 5.8, 5.8, 'none', 0, B, 1.1) + hammer(P),
    'doom_screech': ''.join(el(8, 8, r, r, 'none', 0, c, 1.3) for r, c in ((5.8, PK), (3.8, Y))) + ball(8, 8, 1.7, W_),
    'halo': ball(8, 10.2, 3.4, B) + el(8, 4.4, 4.8, 1.6, 'none', 0, O, 2.4) + el(8, 4.4, 4.8, 1.6, 'none', 0, Y, 1.2),
    'minefield': egg(5, 5.6, .95) + egg(11, 5.6, .95) + egg(8, 10.8, .95),
    'napalm_pods': flame(8, 11, .75) + rocket(8.6, 5, .9),
    'pinball': pa('M3 11 L5.4 5 L8 11 L10.4 5', 'none', W_, 1) + ball(11.6, 5, 2.2, G_),
    'thunderhead': pa('M4 8 Q2 7.6 2.8 5.6 Q3.6 4.2 5.2 4.6 Q6.4 2 9 2.8 Q11 3 11.2 4.8 Q13.6 4.8 13.2 6.8 Q12.8 8.2 11 8Z', W_, O, .8) + bolt(8, 10.6, .72),
}
for n, f in ICONS.items():
    sheet('icon_' + n, 16, 16, [rc(.6, .6, 14.8, 14.8, '#6a4fd0', 3.8, '#a890ff', 1) + f], res=10)
for n, f in EVOS.items():
    sheet('icon_' + n, 16, 16, [rc(.7, .7, 14.6, 14.6, '#8a3fb8', 3.8, '#ffd23f', 1.4) + f], res=10)
