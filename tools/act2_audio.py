#!/usr/bin/env python3
"""Sons do Ato 2: mar, buzina do navio, hospital, elevador, gaveta, metro inundado, zumbido da Fenda, telefone público e gravação.
Uso: python3 tools/act2_audio.py [pasta_do_projeto]"""
import os, sys, wave
import numpy as np

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "audio", "act2")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(411)
SR = 22050
TAU = 2 * np.pi


def save(name, x, peak):
    x = x / np.abs(x).max() * peak
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def band(x, lo, hi):
    """Passa-banda no espetro: o som dá a volta sem estalido, por isso serve para loops."""
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    return np.fft.irfft(X / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4), len(x))


def add(buf, t, s):
    np.add.at(buf, (int(t * SR) + np.arange(len(s))) % len(buf), s)


def T(sec):
    return np.arange(int(SR * sec)) / SR


def noise(sec):
    return rng.normal(size=int(SR * sec))


# mar contra o cais: 19 s (metade da chuva), com ondas e água nas estacas
t = T(19)
swell = 0.35 + 0.65 * (0.5 + 0.5 * np.sin(TAU * 3 * t / 19)) ** 2
x = band(noise(19), 60, 500) * swell + band(noise(19), 500, 2600) * (0.5 + 0.5 * np.sin(TAU * 3 * t / 19 - 0.9)) ** 5 * 0.7
for _ in range(26):
    u = T(0.25); add(x, rng.uniform(0, 19), np.sin(TAU * (260 + rng.uniform(0, 200)) * u * (1 + u)) * np.exp(-u * 22) * np.minimum(1, u / 0.01) * 0.05 * rng.uniform(0.3, 1))
save("sea_loop.wav", x, 0.5)

# buzina do navio que nunca descarrega
t = T(6)
x = sum(np.sin(TAU * f * t + 0.8 * np.sin(TAU * f * t)) / (i + 1) for i, f in enumerate((82.4, 110, 164.8)))
save("ship_horn.wav", band(x * np.minimum(1, t / 0.5) * np.minimum(1, (6 - t) / 2.2), 50, 700), 0.6)

# hospital: lâmpadas a zumbir, ventilação e um monitor cardíaco ao longe
t = T(8)
x = band(noise(8), 90, 420) * 0.5 + sum(np.sin(TAU * 100 * k * t) / k for k in (1, 2, 3, 5)) * 0.025
for k in range(8):
    u = T(0.12); add(x, k + 0.2, np.sin(TAU * 880 * u) * np.minimum(1, u / 0.005) * np.minimum(1, (0.12 - u) / 0.02) * 0.05)
save("hospital_loop.wav", x, 0.4)

# elevador: motor que arranca, viaja e pára
t = T(5)
rpm = np.interp(t, [0, 0.8, 4.0, 4.8, 5], [0.3, 1, 1, 0.2, 0.1])
ph = TAU * np.cumsum(58 * rpm) / SR
x = (np.sin(ph) + 0.5 * np.sin(ph * 2) + 0.25 * np.sin(ph * 5)) * rpm + band(noise(5), 80, 700) * 0.7 * rpm
for at in (0.05, 4.6):
    u = T(0.35); add(x, at, band(noise(0.35), 80, 1600) * np.exp(-u * 16) * 4)
save("elevator.wav", x * np.minimum(1, (5 - t) / 0.2), 0.6)

# gaveta da morgue: corrediças e batida
t = T(1.6)
x = band(noise(1.6), 300, 3200) * np.interp(t, [0, 0.1, 1.1, 1.2, 1.6], [0, 0.7, 0.9, 0, 0]) * (0.6 + 0.4 * np.sin(TAU * 23 * t))
x += sum(np.sin(TAU * f * t) for f in (610, 1130)) * 0.05 * np.interp(t, [0, 0.2, 1.1, 1.2, 1.6], [0, 1, 0.6, 0, 0])
u = T(0.45); hit = band(noise(0.45), 60, 900) * np.exp(-u * 14) * 4 + sum(np.sin(TAU * f * u) * np.exp(-u * 9) for f in (180, 417, 733)) * 0.6
x[int(1.13 * SR):int(1.13 * SR) + len(hit)] += hit[:len(x) - int(1.13 * SR)]
save("drawer.wav", x, 0.7)

# metro inundado: pingos com eco e um túnel que respira
n = 12
x = band(noise(n), 40, 160) * (0.7 + 0.3 * np.sin(TAU * 2 * T(n) / n)) * 0.8
for _ in range(17):
    at, f, a = rng.uniform(0, n), rng.uniform(900, 1900), rng.uniform(0.2, 1)
    for e in range(5):
        u = T(0.18); add(x, at + e * 0.17, np.sin(TAU * f * u * (1 + 0.8 * u)) * np.exp(-u * 38) * np.minimum(1, u / 0.002) * a * 0.42 ** e * 0.6)
save("metro_loop.wav", x, 0.5)

# A Fenda: acorde grave desafinado com estática; repete-se de 8 em 8 segundos
t = T(8)
x = sum(np.sin(TAU * round(f * 8) / 8 * t + p) for f, p in ((55, 0), (55.375, 1), (82.5, 2), (87.25, 0.5), (110.125, 3))) * (0.75 + 0.25 * np.sin(TAU * t / 4))
gate = np.repeat(rng.random(8 * 16) < 0.12, SR // 16)
gate = np.pad(gate, (0, len(t) - len(gate)))
x += band(noise(8), 1200, 7000) * gate * 0.9
save("seam_loop.wav", x, 0.45)

# telefone público: dois toques e silêncio (loop de 4 s)
t = T(4)
on = ((t < 0.45) | ((t > 0.65) & (t < 1.1))).astype(float)
on = np.convolve(on, np.ones(200) / 200, "same")
bell = (np.sin(TAU * 1220 * t) + 0.8 * np.sin(TAU * 1480 * t) + 0.3 * np.sin(TAU * 2960 * t)) * (0.55 + 0.45 * np.sign(np.sin(TAU * 21 * t)))
save("payphone_ring.wav", band(bell * on, 500, 5000), 0.5)

# gravação: estática de linha com uma voz que não se percebe, cortada de repente
t = T(20)
syll = np.zeros(len(t)); f0 = np.zeros(len(t))
k = 0.6
while k < 19.4:
    d = rng.uniform(0.09, 0.24); i0, i1 = int(k * SR), min(len(t), int((k + d) * SR))
    syll[i0:i1] = np.sin(np.pi * np.linspace(0, 1, i1 - i0)) * rng.uniform(0.6, 1); f0[i0:i1] = rng.uniform(98, 132)
    k += d + (rng.uniform(0.02, 0.06) if rng.random() < 0.8 else rng.uniform(0.3, 0.7))
f0 = np.convolve(np.where(f0 > 0, f0, 112), np.ones(900) / 900, "same")
ph = TAU * np.cumsum(f0) / SR
v = sum(np.sin(ph * h) / h ** 0.7 for h in range(1, 14)) * syll
x = band(v, 350, 1500) * 1.6 + band(noise(20), 400, 3200) * 0.18
x[int(19.45 * SR):] = 0
save("voicemail.wav", x, 0.5)

# olhares: pancada grave quando a rua inteira se vira
t = T(3)
x = np.sin(TAU * np.cumsum(np.interp(t, [0, 0.3, 3], [70, 38, 30])) / SR) * np.exp(-t * 1.6) + band(noise(3), 60, 400) * np.exp(-t * 2.5) * 1.2
save("stare_hit.wav", x * np.minimum(1, (3 - t) / 0.4), 0.8)
print("sons do Ato 2:", len([f for f in os.listdir(OUT) if f.endswith(".wav")]))
