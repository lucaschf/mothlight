"""Sintetiza os sons do jogo (sem banco de sons): chuva em loop e passos da Lume em pedra molhada e em poça.

Uso: python -E art/sons.py   ->  godot/assets/sons/*.wav
"""
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
SAIDA = Path(__file__).resolve().parent.parent / "godot/assets/sons"
rng = np.random.default_rng(7)


def banda(x, lo, hi, ordem=4):
    sos = signal.butter(ordem, [lo, hi], btype="band", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def passa_baixa(x, hz, ordem=4):
    return signal.sosfilt(signal.butter(ordem, hz, fs=SR, output="sos"), x)


def passa_alta(x, hz, ordem=4):
    return signal.sosfilt(signal.butter(ordem, hz, btype="high", fs=SR, output="sos"), x)


def env(n, ataque, queda):
    """Envelope: sobe em `ataque` segundos e cai exponencialmente com constante `queda`."""
    t = np.arange(n) / SR
    return np.minimum(1.0, t / max(ataque, 1e-4)) * np.exp(-np.maximum(0.0, t - ataque) / queda)


def gota(dur, f0, f1, queda, amp):
    """Plinc de gota: seno que sobe de tom (a bolha que se forma) e some rápido."""
    n = int(dur * SR)
    f = np.linspace(f0, f1, n)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(n, 0.001, queda) * amp


def salvar(nome, x, pico=0.7):
    x = x / (np.abs(x).max() + 1e-9) * pico
    SAIDA.mkdir(parents=True, exist_ok=True)
    wavfile.write(SAIDA / f"{nome}.wav", SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))
    print(nome, f"{x.shape[0] / SR:.2f}s")


# ---------- chuva (estéreo, emenda sem corte) ----------
def chuva(dur=24.0, emenda=2.0):
    n = int((dur + emenda) * SR)
    canais = []
    for lado in range(2):
        chiado = banda(rng.standard_normal(n), 500, 8000) * 0.5
        chiado *= 1 + 0.15 * np.sin(2 * np.pi * np.arange(n) / SR * (0.07 + lado * 0.02))   # rajadas lentas
        grave = passa_baixa(np.cumsum(rng.standard_normal(n)) * 0.02, 250)
        grave -= passa_baixa(grave, 20)
        canais.append(chiado + grave * 0.8)
    st = np.stack(canais, 1)
    # milhares de pingos miúdos no chão de pedra
    for _ in range(int(380 * (dur + emenda))):
        i = rng.integers(0, n - 2000)
        k = int(rng.uniform(0.002, 0.009) * SR)
        p = banda(rng.standard_normal(k), 1500, 9000, 2) * env(k, 0.0005, rng.uniform(0.001, 0.004)) * rng.uniform(0.15, 0.6)
        pan = rng.uniform(0, 1)
        st[i:i + k, 0] += p * (1 - pan)
        st[i:i + k, 1] += p * pan
    # gotas maiores caindo em poças e no canal
    for _ in range(int(7 * (dur + emenda))):
        i = rng.integers(0, n - SR // 5)
        g = gota(0.12, rng.uniform(700, 1400), rng.uniform(1600, 2600), rng.uniform(0.015, 0.04), rng.uniform(0.3, 0.8))
        pan = rng.uniform(0.1, 0.9)
        st[i:i + len(g), 0] += g * (1 - pan)
        st[i:i + len(g), 1] += g * pan
    # emenda: o fim se mistura no começo, para o loop não estalar
    m = int(emenda * SR)
    a = np.linspace(0, 1, m)[:, None]
    corpo = st[:n - m].copy()
    corpo[:m] = corpo[:m] * a + st[n - m:] * (1 - a)
    return corpo


# ---------- passos ----------
def passo(molhado=0.3, poca=False):
    n = int(0.32 * SR)
    t = np.arange(n) / SR
    # calcanhar da botinha: batida curta e grave (ela é pequena, então leve)
    baque = passa_baixa(rng.standard_normal(n), 220) * env(n, 0.002, 0.025) * 2.2
    baque += np.sin(2 * np.pi * rng.uniform(85, 120) * t) * env(n, 0.001, 0.02) * 0.35
    # sola raspando nas pedras
    atraso = int(rng.uniform(0.018, 0.035) * SR)
    raspa = np.zeros(n)
    k = n - atraso
    raspa[atraso:] = banda(rng.standard_normal(k), 900, 4500) * env(k, 0.004, rng.uniform(0.02, 0.04)) * 0.5
    # água: respingo fininho (pedra molhada) ou chapinhar (poça)
    k = n
    if poca:
        agua = banda(rng.standard_normal(k), 400, 6500) * env(k, 0.006, 0.09) * 1.2
        for _ in range(rng.integers(3, 6)):
            i = rng.integers(int(0.01 * SR), int(0.12 * SR))
            g = gota(0.06, rng.uniform(500, 900), rng.uniform(1100, 1800), rng.uniform(0.01, 0.025), rng.uniform(0.2, 0.5))
            agua[i:i + len(g)] += g
        baque *= 0.6
    else:
        agua = passa_alta(rng.standard_normal(k), 2500) * env(k, 0.003, 0.03) * molhado
    x = baque + raspa + agua
    return x * np.minimum(1, (n - np.arange(n)) / (0.02 * SR))   # cauda sem corte


# ---------- acolher: a sombra vira mariposa ----------
def sino(f, dur, queda, amp):
    """Nota de carrilhão suave: fundamental com parciais levemente fora da série (brilho de metal) e um vibrato lento."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for mult, a, q in [(1.0, 1.0, 1.0), (2.0, 0.35, 0.6), (2.76, 0.18, 0.35), (4.07, 0.08, 0.2)]:
        x += np.sin(2 * np.pi * f * mult * t + 0.002 * np.sin(2 * np.pi * 5.2 * t)) * a * np.exp(-t / (queda * q))
    return x * np.minimum(1.0, t / 0.004) * amp


def eco(st, atrasos=((0.11, 0.35), (0.23, 0.22), (0.37, 0.14), (0.53, 0.08))):
    """Um quarto pequeno: repetições abafadas que cruzam de um lado para o outro."""
    out = st.copy()
    for k, (d, g) in enumerate(atrasos):
        i = int(d * SR)
        for c in range(2):
            out[i:, c] += passa_baixa(st[:-i, (c + k) % 2], 3500, 2) * g
    return out


def acolher(dur=2.6):
    n = int(dur * SR)
    st = np.zeros((n, 2))
    # arpejo que sobe devagar (sol maior com nona): quentinho, sem drama
    notas = [(392.0, 0.00, 0.35), (493.9, 0.12, 0.6), (587.3, 0.24, 0.45), (880.0, 0.40, 0.75), (784.0, 0.52, 0.5)]
    for f, ini, pan in notas:
        x = sino(f, dur - ini, 0.9, 0.5)
        i = int(ini * SR)
        st[i:, 0] += x * (1 - pan)
        st[i:, 1] += x * pan
    # bater de asinhas: chiado leve pulsando rápido, crescendo e sumindo, passando da esquerda para a direita
    t = np.arange(n) / SR
    asas = banda(rng.standard_normal(n), 2500, 9000, 2) * (0.5 + 0.5 * np.sin(2 * np.pi * 17 * t)) ** 2
    asas *= np.exp(-((t - 0.75) / 0.35) ** 2) * 0.12
    pan = np.clip((t - 0.3) / 1.0, 0, 1)
    st[:, 0] += asas * (1 - pan)
    st[:, 1] += asas * pan
    # um respiro grave no começo, a sombra soltando o frio
    k = int(0.5 * SR)
    sopro = passa_baixa(rng.standard_normal(k), 400) * env(k, 0.12, 0.15) * 0.25
    st[:k] += sopro[:, None]
    st = eco(st)
    return st * np.minimum(1, (n - np.arange(n)) / (0.15 * SR))[:, None]


if __name__ == "__main__":
    salvar("acolher", acolher(), pico=0.6)
    salvar("chuva", chuva(), pico=0.55)
    for i in range(6):
        salvar(f"passo-{i + 1}", passo(molhado=rng.uniform(0.2, 0.45)))
    for i in range(3):
        salvar(f"passo-poca-{i + 1}", passo(poca=True))
