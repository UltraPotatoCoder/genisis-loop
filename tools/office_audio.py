#!/usr/bin/env python3
"""Sons do escritório: teclado, vozes indistintas e telefone ao longe. Uso: office_audio.py [pasta_do_projeto]"""
import os, sys, wave
import numpy as np
P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SR = 22050
rng = np.random.default_rng(412)

def save(name, x, peak):
    x = x / np.abs(x).max() * peak
    with wave.open(os.path.join(P, "audio/office", name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def band(x, lo, hi):
    """Filtro passa-banda circular (FFT), para o loop fechar sem estalido."""
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    return np.fft.irfft(X * g, len(x))

def add(buf, i, s):
    np.add.at(buf, (i + np.arange(len(s))) % len(buf), s)

# teclado mecânico antigo: toque, fundo da tecla e retorno, em grupos de palavras
n = SR * 9; buf = np.zeros(n); t = 0.1
while t < 8.6:
    for _ in range(rng.integers(3, 9)):
        if t > 8.7: break
        for dt, amp, dec in [(0, .45, .003), (.012, 1.0, .007), (.085, .35, .004)]:
            m = int(SR * .05); e = np.exp(-np.arange(m) / SR / dec)
            hit = rng.normal(size=m) * e + .8 * np.sin(2 * np.pi * rng.uniform(190, 320) * np.arange(m) / SR) * np.exp(-np.arange(m) / SR / .012)
            add(buf, int((t + dt) * SR), hit * amp * rng.uniform(.5, 1))
        t += rng.uniform(.085, .19)
    t += rng.uniform(.2, .75)
save("typing_loop.wav", band(buf, 160, 4200), .6)

# vozes indistintas: fonte glótica com formantes que mudam a cada sílaba, abafadas como através de uma parede
VOWELS = [(730, 1090), (530, 1840), (390, 1990), (570, 840), (440, 1020), (300, 870)]
def murmur(name, f0, form):
    n = SR * 11; out = np.zeros(n); t = 0.05
    while t < 10.4:
        words = rng.integers(4, 10); base = f0 * rng.uniform(.95, 1.1)
        for k in range(words):
            if t > 10.5: break
            dur = rng.uniform(.11, .24); m = int(SR * dur); tt = np.arange(m) / SR
            pitch = base * (1.08 - .2 * k / words + rng.uniform(-.04, .04)) * (1 + .03 * np.sin(2 * np.pi * 4.6 * tt))
            ph = 2 * np.pi * np.cumsum(pitch) / SR
            f1, f2 = VOWELS[rng.integers(len(VOWELS))]; f1 *= form; f2 *= form
            s = np.zeros(m)
            for h in range(1, 26):
                fh = h * f0
                g = np.exp(-((fh - f1) / 110) ** 2) + .45 * np.exp(-((fh - f2) / 160) ** 2) + .05 / h
                s += g / h ** .6 * np.sin(h * ph)
            env = np.sin(np.pi * np.minimum(1, np.arange(m) / m)) ** .6
            s = s * env + rng.normal(size=m) * .05 * env
            add(out, int(t * SR), s * rng.uniform(.6, 1))
            t += dur * rng.uniform(.85, 1.1)
        t += rng.uniform(.35, .9)
    save(name, band(out, 120, 1300), .55)
murmur("murmur_low.wav", 108, 1.0)
murmur("murmur_high.wav", 196, 1.16)

# telefone de campainha: dois toques e silêncio
n = int(SR * 5.0); x = np.zeros(n)
for start in (0.0, 0.6):
    m = int(SR * .42); tt = np.arange(m) / SR
    trill = .5 + .5 * np.sign(np.sin(2 * np.pi * 22 * tt))
    s = sum(a * np.sin(2 * np.pi * f * tt) for f, a in [(1180, 1), (1490, .8), (2720, .35), (3310, .2)])
    s *= np.convolve(trill, np.ones(60) / 60, "same") * np.minimum(1, tt / .01)
    add(x, int(start * SR), s)
    tail = np.arange(int(SR * .7)) / SR
    add(x, int((start + .42) * SR), np.sin(2 * np.pi * 1180 * tail) * np.exp(-tail / .16) * .5)
save("phone_ring.wav", band(x, 500, 3800), .5)
