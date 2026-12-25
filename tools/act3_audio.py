#!/usr/bin/env python3
"""Sons do Ato 3: cidade, estação, Ledger, sinal dos altifalantes, voz do Aurel, despertadores das 06:47, porta de betão,
sussurros, coração, boletim do tempo e quebra de imagem.
Uso: python3 tools/act3_audio.py [pasta_do_projeto]"""
import os, sys, wave
import numpy as np

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "audio", "act3")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(949)
SR = 22050
TAU = 2 * np.pi


def save(name, x, peak):
    x = x / np.abs(x).max() * peak
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def band(x, lo, hi):
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    return np.fft.irfft(X / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4), len(x))


def add(buf, t, s):
    np.add.at(buf, (int(t * SR) + np.arange(len(s))) % len(buf), s)


def T(sec):
    return np.arange(int(SR * sec)) / SR


def noise(sec):
    return rng.normal(size=int(SR * sec))


def voice(sec, pitch, start=0.1, stop=None, pauses=0.8):
    """Fala que não se percebe: sílabas com a melodia de quem lê um papel."""
    stop = stop or sec - 0.2
    t = T(sec); syll = np.zeros(len(t)); f0 = np.zeros(len(t)); k = start
    while k < stop:
        d = rng.uniform(0.09, 0.22); a, b = int(k * SR), min(len(t), int((k + d) * SR))
        syll[a:b] = np.sin(np.pi * np.linspace(0, 1, b - a)) * rng.uniform(0.6, 1); f0[a:b] = pitch * rng.uniform(0.88, 1.16)
        k += d + (rng.uniform(0.02, 0.05) if rng.random() < pauses else rng.uniform(0.2, 0.5))
    f0 = np.convolve(np.where(f0 > 0, f0, pitch), np.ones(900) / 900, "same")
    ph = TAU * np.cumsum(f0) / SR
    return sum(np.sin(ph * h) / h ** 0.7 for h in range(1, 14)) * syll


# cidade: vento entre torres, um zumbido afinado e uma máquina muito longe (19 s = metade da chuva)
t = T(19)
x = band(noise(19), 50, 260) * (0.7 + 0.3 * np.sin(TAU * 2 * t / 19)) + band(noise(19), 500, 1300) * 0.1 * (0.5 + 0.5 * np.sin(TAU * 3 * t / 19)) ** 3
x += sum(np.sin(TAU * round(f * 19) / 19 * t) * a for f, a in ((49, 0.5), (73.5, 0.3), (98.2, 0.22), (147, 0.08)))
for k in range(5):
    u = T(1.2); add(x, k * 3.8 + 0.6, band(noise(1.2), 60, 380) * np.exp(-u * 5) * 1.3)
save("city_loop.wav", x, 0.45)

# estação: ventilação e tubos catódicos
t = T(8)
x = band(noise(8), 90, 480) * 0.6 + sum(np.sin(TAU * 50 * k * t) / k for k in (1, 2, 4, 6)) * 0.1 + np.sin(TAU * 7800 * t) * 0.004
save("station_loop.wav", x, 0.32)

# Ledger: milhares de relés e uma nota que respira
t = T(8)
x = sum(np.sin(TAU * round(f * 8) / 8 * t + p) for f, p in ((41.25, 0), (61.9, 1), (82.6, 2), (123.5, 0.4))) * (0.7 + 0.3 * np.sin(TAU * t / 8)) * 0.6 + band(noise(8), 200, 900) * 0.25
for k in range(190):
    u = T(0.012); add(x, rng.uniform(0, 8), rng.normal(size=len(u)) * np.exp(-u * 500) * rng.uniform(0.1, 0.7))
save("ledger_loop.wav", x, 0.42)

# sinal dos altifalantes: três notas, a última ligeiramente ao lado
x = np.zeros(int(SR * 2.4))
for at, f in ((0.0, 659.3), (0.38, 523.3), (0.76, 388.0)):
    u = T(1.5); add(x, at, (np.sin(TAU * f * u) + 0.3 * np.sin(TAU * 2 * f * u)) * np.exp(-u * 2.6) * np.minimum(1, u / 0.01))
save("pa_chime.wav", x * np.minimum(1, (2.4 - T(2.4)) / 0.3), 0.45)
save("pa_voice.wav", band(voice(3.2, 104), 420, 1900) + band(noise(3.2), 500, 3000) * 0.03, 0.42)

# 06:47: dezenas de despertadores, primeiro desencontrados, depois todos ao mesmo tempo; corta a seco
x = np.zeros(int(SR * 5.0))
for k in range(26):
    f, off, g = rng.uniform(1700, 2300), rng.uniform(0, 0.5), rng.uniform(0.2, 1.0)
    for b in range(10):
        at = b * 0.5 + off * max(0.0, 1 - b / 5)
        if at < 4.85:
            u = T(0.13); s = np.sign(np.sin(TAU * f * u)) * np.minimum(1, u / 0.003) * np.minimum(1, (0.13 - u) / 0.01) * g
            i = int(at * SR); x[i:i + len(s)] += s[:max(0, len(x) - i)]
x = band(x, 700, 5200) + band(noise(5), 30, 90) * np.linspace(0, 3.0, len(x)) ** 1.5
x[int(4.88 * SR):] = 0
save("sync_alarm.wav", x, 0.62)

# porta de betão
t = T(2.6)
x = band(noise(2.6), 40, 420) * np.interp(t, [0, 0.15, 1.9, 2.05, 2.6], [0, 1, 0.8, 0, 0]) * (0.7 + 0.3 * np.sin(TAU * 11 * t))
u = T(0.5); hit = band(noise(0.5), 30, 300) * np.exp(-u * 9) * 5
i = int(2.0 * SR); x[i:i + len(hit)] += hit
save("door_slab.wav", x, 0.75)

# sussurros: várias bocas, nenhuma palavra (loop de 12 s)
x = np.zeros(int(SR * 12))
for v in range(5):
    k = rng.uniform(0, 1)
    while k < 12:
        d = rng.uniform(0.07, 0.2); u = T(d); c = rng.uniform(1500, 4200)
        add(x, k, band(rng.normal(size=len(u)), c * 0.6, c * 1.3) * np.sin(np.pi * u / d) * rng.uniform(0.2, 1))
        k += d + (rng.uniform(0.02, 0.06) if rng.random() < 0.82 else rng.uniform(0.5, 1.6))
save("whisper_loop.wav", x, 0.4)

# coração: loop de um segundo
x = np.zeros(SR)
for at, g in ((0.05, 1.0), (0.3, 0.7)):
    u = T(0.24); add(x, at, np.sin(TAU * np.cumsum(np.interp(u, [0, 0.24], [64, 34])) / SR) * np.exp(-u * 16) * np.minimum(1, u / 0.008) * g)
save("heart_loop.wav", x, 0.8)

# o boletim do tempo, com a voz do rádio
save("report.wav", band(voice(16, 128, 0.4, 15.4, 0.86), 380, 2400) + band(noise(16), 900, 5000) * 0.09, 0.4)

# imagem a partir-se
t = T(0.9)
g = np.repeat(rng.random(30) < 0.55, SR // 33); g = np.pad(g, (0, max(0, len(t) - len(g))))[:len(t)]
x = (band(noise(0.9), 1500, 9000) + np.sign(np.sin(TAU * 93 * t)) * 0.6 + np.sign(np.sin(TAU * 1240 * t)) * 0.25) * g * np.exp(-t * 2)
save("glitch.wav", x, 0.42)

# clique de botão da consola
u = T(0.16); x = band(noise(0.16), 900, 5000) * np.exp(-u * 90) * 2 + np.sin(TAU * 980 * u) * np.exp(-u * 30) * 0.5
save("button.wav", x, 0.5)
print("sons do Ato 3:", len([f for f in os.listdir(OUT) if f.endswith(".wav")]))
