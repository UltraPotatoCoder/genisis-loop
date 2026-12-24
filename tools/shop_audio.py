#!/usr/bin/env python3
"""Sons das lojas: valsa da jukebox (38 s, como a chuva), máquinas de lavar, campainha da porta e loiça do café.
Uso: python3 tools/shop_audio.py [pasta_do_projeto]"""
import os, sys, wave
import numpy as np

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "audio", "shops")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(647)


def save(name, x, peak, sr):
    x = x / np.abs(x).max() * peak
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def band(x, lo, hi, sr):
    f = np.fft.rfftfreq(len(x), 1 / sr); X = np.fft.rfft(x)
    return np.fft.irfft(X / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4), len(x))


def add(buf, t, s, sr):
    np.add.at(buf, (int(t * sr) + np.arange(len(s))) % len(buf), s)


# valsa lenta e gasta: 16 compassos de 3/4 em 38 segundos
SR = 16000
n = SR * 38; buf = np.zeros(n); beat = 38 / 48
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
def note(m, dur, bright):
    t = np.arange(int(SR * dur)) / SR
    wob = 1 + 0.004 * np.sin(2 * np.pi * 0.7 * t)  # disco empenado
    ph = 2 * np.pi * np.cumsum(hz(m) * wob) / SR
    s = sum(np.sin(ph * k) * bright ** (k - 1) for k in range(1, 6))
    return s * np.exp(-t * 2.2 / dur) * np.minimum(1, t / 0.012) * np.minimum(1, (dur - t) / 0.05)
chords = [(45, (57, 60, 64)), (45, (57, 60, 64)), (50, (57, 62, 65)), (50, (57, 62, 65)), (52, (56, 59, 64)), (52, (56, 62, 64)), (45, (57, 60, 64)), (45, (55, 60, 64)),
          (41, (57, 60, 65)), (41, (57, 60, 65)), (48, (55, 60, 64)), (48, (55, 60, 64)), (50, (57, 62, 65)), (52, (56, 59, 64)), (45, (57, 60, 64)), (45, (57, 60, 64))]
tune = [76, 72, 69, 71, 72, None, 74, 77, 74, 72, 74, None, 71, 68, 71, 74, 72, 71, 72, 69, None, 64, None, None,
        81, 77, 72, 74, 76, 77, 76, 72, 67, 69, 71, 72, 74, 77, 76, 74, 71, 68, 69, None, None, 57, None, None]
for i, (b, c) in enumerate(chords):
    add(buf, i * 3 * beat, note(b - 12, beat * 1.6, 0.5) * 1.1, SR)
    for k in (1, 2):
        for m in c:
            add(buf, (i * 3 + k) * beat, note(m, beat * 0.8, 0.3) * 0.32, SR)
for i, m in enumerate(tune):
    if m:
        add(buf, i * beat + rng.uniform(0, 0.03), note(m, beat * 1.7, 0.42) * 0.8, SR)
crack = np.zeros(n)
for i in rng.integers(0, n, 420):
    crack[i] = rng.uniform(-1, 1)
buf = band(buf, 180, 2600, SR) + band(crack, 500, 5000, SR) * 0.5 + band(rng.normal(size=n), 800, 4000, SR) * 0.02
save("jukebox_waltz.wav", buf, 0.6, SR)

# máquinas de lavar: motor grave e água a bater
SR = 22050; n = SR * 8; t = np.arange(n) / SR
hum = sum(np.sin(2 * np.pi * 50 * k * t) / k for k in (1, 2, 3)) * 0.25
slosh = band(rng.normal(size=n), 150, 900, SR) * (0.25 + 0.75 * np.maximum(0, np.sin(2 * np.pi * 0.625 * t)) ** 2) * 3
thump = np.zeros(n)
for i in range(10):
    m = int(SR * 0.2); tt = np.arange(m) / SR
    add(thump, i * 0.8 + 0.3, np.sin(2 * np.pi * 62 * tt) * np.exp(-tt * 22), SR)
save("washers_loop.wav", hum + slosh + thump * 0.8, 0.5, SR)

# campainha da porta
n = int(SR * 1.6); t = np.arange(n) / SR; x = np.zeros(n)
for d, f in [(0, 2093), (0.16, 1661), (0.33, 2093)]:
    k = int(d * SR); tt = t[: n - k]
    x[k:] += sum(np.sin(2 * np.pi * f * r * tt) * a * np.exp(-tt * q) for r, a, q in [(1, 1, 4), (2.76, .5, 8), (5.4, .25, 14)])
save("door_bell.wav", x, 0.5, SR)

# loiça e máquina de café ao fundo
n = SR * 14; x = np.zeros(n)
for _ in range(26):
    m = int(SR * 0.25); tt = np.arange(m) / SR; f = rng.uniform(2200, 5200)
    s = sum(np.sin(2 * np.pi * f * r * tt) * np.exp(-tt * q) for r, q in [(1, 30), (1.47, 42), (2.1, 60)])
    add(x, rng.uniform(0, 14), s * rng.uniform(0.15, 0.7), SR)
steam = band(rng.normal(size=int(SR * 2.4)), 2500, 7000, SR); e = np.linspace(0, 1, len(steam))
add(x, 6.0, steam * np.sin(np.pi * e) ** 0.5 * 1.1, SR)
save("cafe_loop.wav", x, 0.45, SR)
print("sons em", OUT)
