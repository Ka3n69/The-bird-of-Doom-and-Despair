import numpy as np, wave, sys, os
SR = 44100
out = sys.argv[1]
rng = np.random.default_rng(7)

def t(d): return np.arange(int(SR * d)) / SR
def env(n, attack=0.003, power=2.0):
    x = np.linspace(0, 1, n); a = int(SR * attack)
    e = (1 - x) ** power
    if a > 0: e[:a] *= np.linspace(0, 1, a)
    return e
def sweep(f0, f1, d, kind="sine"):
    tt = t(d); f = np.geomspace(f0, f1, len(tt)); ph = 2 * np.pi * np.cumsum(f) / SR
    if kind == "square": return np.sign(np.sin(ph))
    if kind == "saw": return 2 * ((ph / (2 * np.pi)) % 1) - 1
    return np.sin(ph)
def noise(d): return rng.uniform(-1, 1, int(SR * d))
def lowpass(x, k=8):
    return np.convolve(x, np.ones(k) / k, mode="same")
def save(name, x, vol=0.8):
    x = x / (np.max(np.abs(x)) + 1e-9) * vol
    data = (x * 32767).astype(np.int16)
    with wave.open(os.path.join(out, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data.tobytes())
def mix(*parts):
    n = max(len(p) for p in parts); y = np.zeros(n)
    for p in parts: y[:len(p)] += p
    return y

save("shoot", sweep(1100, 480, 0.07, "square") * env(int(SR*0.07)) * 0.5, 0.45)
save("hit", mix(lowpass(noise(0.06), 6) * env(int(SR*0.06), power=3), sweep(320, 120, 0.06) * env(int(SR*0.06))), 0.6)
save("kill", mix(sweep(700, 110, 0.16) * env(int(SR*0.16)), lowpass(noise(0.12), 4) * env(int(SR*0.12), power=4) * 0.7), 0.8)
save("smash", mix(sweep(160, 38, 0.32) * env(int(SR*0.32), power=1.5), lowpass(noise(0.22), 3) * env(int(SR*0.22), power=3) * 0.9, sweep(900, 200, 0.05, "square") * env(int(SR*0.05)) * 0.4), 0.95)
d = 0.45; tt = t(d)
metal = sum(np.sin(2*np.pi*f*tt) * a for f, a in [(1240, 1), (1870, .7), (2710, .5), (3990, .3)])
save("parry", mix(metal * env(len(tt), power=2.5), lowpass(noise(0.03), 2) * 0.8), 0.9)
save("launch", lowpass(noise(0.25), 3) * np.linspace(0.2, 1, int(SR*0.25)) * env(int(SR*0.25), power=1) + sweep(300, 1400, 0.25) * 0.3 * env(int(SR*0.25)), 0.6)
save("hurt", mix(sweep(260, 90, 0.3, "saw") * env(int(SR*0.3), power=1.5), lowpass(noise(0.15), 5) * env(int(SR*0.15)) * 0.6), 0.85)
save("pickup", sweep(1200, 1900, 0.06) * env(int(SR*0.06), power=1.5), 0.35)
def arp(freqs, step, kind="square"):
    return np.concatenate([np.sign(np.sin(2*np.pi*f*t(step))) * env(int(SR*step), power=1.2) if kind=="square" else np.sin(2*np.pi*f*t(step)) * env(int(SR*step), power=1.2) for f in freqs])
save("levelup", arp([523, 659, 784, 1047], 0.07) * 0.6, 0.5)
save("rankup", arp([784, 988, 1175, 1568], 0.05) * 0.6, 0.5)
save("close", sweep(1500, 2200, 0.08) * env(int(SR*0.08)), 0.35)
save("death", mix(sweep(400, 40, 0.9, "saw") * env(int(SR*0.9), power=1.2), lowpass(noise(0.6), 3) * env(int(SR*0.6), power=2)), 0.9)
save("start", arp([392, 523, 784], 0.08), 0.45)

# power-up: rising sparkle arpeggio over a whoosh
spark = arp([659, 880, 1175, 1568, 2093], 0.045, kind="sine")
save("powerup", mix(spark, lowpass(noise(0.3), 3) * np.linspace(0, 1, int(SR*0.3)) * env(int(SR*0.3), power=0.6) * 0.25), 0.6)

# Placeholder music loop: 8 bars at 128 BPM in A minor (kick, clap, hats, bass, lead).
def music_loop(path, bpm=128, bars=8, sr=22050):
    beat = 60.0 / bpm
    n = int(sr * beat * 4 * bars)
    y = np.zeros(n)
    def put(x, at):
        i = int(at * sr); j = min(n, i + len(x)); y[i:j] += x[: j - i]
    def tt(d): return np.arange(int(sr * d)) / sr
    def env2(d, p=2.0): x = np.linspace(0, 1, int(sr * d)); return (1 - x) ** p
    kick_d = 0.22; k_t = tt(kick_d)
    kick = np.sin(2 * np.pi * np.cumsum(np.geomspace(140, 45, len(k_t))) / sr) * env2(kick_d, 1.5)
    hat = rng.uniform(-1, 1, int(sr * 0.04)); hat = (hat - np.convolve(hat, np.ones(4) / 4, mode="same")) * env2(0.04, 3)
    clap = rng.uniform(-1, 1, int(sr * 0.12)) * env2(0.12, 3)
    roots = [110.0, 87.31, 130.81, 98.0]  # A, F, C, G
    for b in range(bars * 4):
        t0 = b * beat
        put(kick, t0)
        put(hat * 0.35, t0 + beat / 2)
        if b % 2 == 1: put(clap * 0.45, t0)
        root = roots[(b // 8) % 4]
        for s in range(2):  # eighth-note bass, root then octave
            f = root * (1 if s == 0 else 2)
            d = beat / 2; x = tt(d)
            saw = 2 * ((f * x) % 1) - 1
            put(np.convolve(saw, np.ones(6) / 6, mode="same") * env2(d, 0.8) * 0.35, t0 + s * d)
        chord = [root * 4, root * 4 * 1.189, root * 4 * 1.498]
        for s in range(4):  # sixteenth-note lead arpeggio
            f = chord[(b * 4 + s) % 3]; d = beat / 4; x = tt(d)
            put(np.sign(np.sin(2 * np.pi * f * x)) * env2(d, 2.5) * 0.09, t0 + s * d)
    y = y / np.max(np.abs(y)) * 0.8
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((y * 32767).astype(np.int16).tobytes())

os.makedirs(os.path.join(out, "..", "music"), exist_ok=True)
music_loop(os.path.join(out, "..", "music", "placeholder_loop_128bpm.wav"))

# shield block: a dull thump plus a short wood-and-metal clank
d = 0.18; tt = t(d)
clank = sum(np.sin(2*np.pi*f*tt) * a for f, a in [(620, 1), (930, .6), (1480, .35)]) * env(len(tt), power=4)
thump = sweep(180, 70, 0.12) * env(int(SR*0.12), power=2)
save("block", mix(thump, clank * 0.8, lowpass(noise(0.05), 3) * env(int(SR*0.05), power=3) * 0.6), 0.9)
