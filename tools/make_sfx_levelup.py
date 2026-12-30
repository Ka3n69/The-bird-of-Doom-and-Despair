"""Level-up jackpot screen sounds: slot tick, reel stop ding, jackpot fanfare.
Usage: python3 tools/make_sfx_levelup.py assets/sfx"""
import numpy as np, wave, sys, os
SR = 44100
out = sys.argv[1]

def t(d): return np.arange(int(SR * d)) / SR
def env(n, power=2.0, attack=0.002):
    x = np.linspace(0, 1, n); e = (1 - x) ** power
    a = int(SR * attack); e[:a] *= np.linspace(0, 1, a)
    return e
def tone(f, d, kind="sine"):
    ph = 2 * np.pi * f * t(d)
    return np.sign(np.sin(ph)) if kind == "square" else np.sin(ph)
def save(name, x, vol=0.8):
    x = x / (np.max(np.abs(x)) + 1e-9) * vol
    with wave.open(os.path.join(out, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

# tick: tiny square blip, like a slot reel clicking past
save("tick", tone(1800, 0.025, "square") * env(int(SR * 0.025), 3), 0.25)
# ding: bell (two partials) when a reel stops
d = 0.35
save("ding", (tone(1568, d) + 0.5 * tone(2350, d) + 0.25 * tone(3136, d)) * env(int(SR * d), 2.5), 0.5)
# jackpot: fast rising arpeggio then a held major chord with shimmer
notes = [523, 659, 784, 1047, 1319, 1568]
step = 0.06
arp = np.zeros(int(SR * (step * len(notes) + 0.9)))
for i, f in enumerate(notes):
    s = int(SR * step * i); seg = tone(f, 0.2, "square") * env(int(SR * 0.2), 2) * 0.5
    arp[s:s + len(seg)] += seg
s = int(SR * step * len(notes)); cd = 0.9
chord = sum(tone(f, cd) for f in (1047, 1319, 1568, 2093)) * env(int(SR * cd), 1.2)
chord *= 1 + 0.3 * np.sin(2 * np.pi * 9 * t(cd))
arp[s:s + len(chord)] += chord * 0.6
save("jackpot", arp, 0.6)
