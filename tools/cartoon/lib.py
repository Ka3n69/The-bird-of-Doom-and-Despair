"""Vector drawing helpers for the cartoon art. Units are the game's sprite pixels (drawn at 3x)."""
import math

O = '#3b2063'      # ink: every outline
GOLD = '#ffb61e'   # elite outline
SHEETS = {}        # name -> (pixel width, pixel height, svg)


def el(cx, cy, rx, ry, f, rot=0, s=None, w=.9, x=''):
    st = f'stroke="{s}" stroke-width="{w}"' if s else ''
    return f'<ellipse cx="{cx:.2f}" cy="{cy:.2f}" rx="{rx:.2f}" ry="{ry:.2f}" fill="{f}" transform="rotate({rot} {cx:.2f} {cy:.2f})" {st} {x}/>'


def pa(d, f='none', s=O, w=.9, x=''):
    st = f'stroke="{s}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"' if s else ''
    return f'<path d="{d}" fill="{f}" {st} {x}/>'


def rc(x, y, w, h, f, r=0, s=None, sw=.8, e=''):
    st = f'stroke="{s}" stroke-width="{sw}"' if s else ''
    return f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" rx="{r}" fill="{f}" {st} {e}/>'


def g(body, t='', x=''):
    return f'<g transform="{t}" {x}>{body}</g>'


def rg(i, a, b, c):
    return f'<radialGradient id="{i}" cx=".38" cy=".28" r=".85"><stop offset="0" stop-color="{a}"/><stop offset=".5" stop-color="{b}"/><stop offset="1" stop-color="{c}"/></radialGradient>'


def lg(i, *st, v=1):
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="{0 if v else 1}" y2="{1 if v else 0}">' + ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in st) + '</linearGradient>'


def star(cx, cy, r, n=5, k=.55, rot=-90.):
    pts = []
    for i in range(2 * n):
        q = math.radians(rot + i * 180 / n)
        rr = r if i % 2 == 0 else r * k
        pts.append(f'{cx + rr * math.cos(q):.2f} {cy + rr * math.sin(q):.2f}')
    return 'M' + ' L'.join(pts) + 'Z'


def scallop(cx, cy, r, n, bump, rot=0.):
    """A ring of rounded petals."""
    d = ''
    for i in range(n + 1):
        a = math.radians(rot + i * 360 / n)
        p = f'{cx + r * math.cos(a):.2f} {cy + r * math.sin(a):.2f}'
        d += ('M' if i == 0 else f'A{bump} {bump} 0 0 1 ') + p + ' '
    return d + 'Z'


def arc(cx, cy, r, a0, a1):
    a0, a1 = math.radians(a0), math.radians(a1)
    return f'M{cx + r * math.cos(a0):.2f} {cy + r * math.sin(a0):.2f} A{r} {r} 0 {int(a1 - a0 > math.pi)} 1 {cx + r * math.cos(a1):.2f} {cy + r * math.sin(a1):.2f}'


def eye(x, y, r, px, py, pr=.55, o=O):
    return el(x, y, r, r * 1.1, '#fff', 0, o, .8) + el(x + px, y + py, r * pr, r * pr * 1.15, '#2a1650') + el(x + px - r * .18, y + py - r * .25, r * .2, r * .2, '#fff')


def sheet(name, w, h, frames, defs='', res=5):
    # each frame is a nested svg, so nothing spills into its neighbour
    b = ''.join(f'<svg x="{i * w}" y="0" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{f}</svg>' for i, f in enumerate(frames))
    n = len(frames)
    W, H = round(w * n * res), round(h * res)
    SHEETS[name] = (W, H, f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {w * n} {h}"><defs>{defs}</defs>{b}</svg>')
