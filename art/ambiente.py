"""Texturas de ambiente feitas por script (sem Gemini): o que dá profundidade e esconde a colagem.

- sombra-contato.png: sombra macia onde as coisas tocam o chão.
- sujeira.png: manchas grandes, escuras e suaves por cima do chão para a repetição do calçamento sumir.
- musgo-mancha-1..3.png e grama-mancha-1..2.png: manchas de musgo e grama com a borda esfarelada,
  no lugar dos polígonos de borda reta.
- vinheta.png: escurece os cantos da tela.
- chao-paralelepipedo-suave.png: o calçamento com o contraste local reduzido (juntas menos marcadas),
  para o chão ler como chão e não como muro de seixos.
- rodape.png: faixa escura na base das fachadas, onde a parede encontra a calçada.

Uso: python -E art/ambiente.py   ->  godot/assets/pecas/*.png
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SAIDA = Path(__file__).resolve().parent.parent / "godot/assets/pecas"
rng = np.random.default_rng(11)


def salvar(nome, rgba):
    Image.fromarray((np.clip(rgba, 0, 1) * 255 + 0.5).astype("uint8")).save(SAIDA / f"{nome}.png", optimize=True)
    print(nome, rgba.shape[1], "x", rgba.shape[0])


def ruido(h, w, escala, oitavas=4, emenda=False):
    """Ruído suave em várias escalas; com emenda=True, repete sem corte."""
    total = np.zeros((h, w))
    amp, peso = 1.0, 0.0
    for o in range(oitavas):
        s = escala / (2 ** o)
        r = rng.standard_normal((h, w))
        r = ndimage.gaussian_filter(r, s, mode="wrap" if emenda else "reflect")
        r /= r.std() + 1e-9
        total += r * amp
        peso += amp
        amp *= 0.5
    return total / peso


def sombra_contato():
    w, h = 512, 160
    y, x = np.mgrid[0:h, 0:w]
    d = np.sqrt(((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2)
    a = np.clip(1 - d, 0, 1) ** 1.6
    rgba = np.zeros((h, w, 4))
    rgba[..., :3] = [0.02, 0.02, 0.05]
    rgba[..., 3] = a
    salvar("sombra-contato", rgba)


def sujeira():
    n = 512
    r = ruido(n, n, 40, 4, emenda=True)
    r = (r - r.min()) / (r.max() - r.min())
    # camada escura por cima do chão: alfa = quanto escurece (até 24%, só nas manchas); assim a noite e as luzes continuam valendo
    rgba = np.zeros((n, n, 4))
    rgba[..., :3] = [0.03, 0.03, 0.05]
    rgba[..., 3] = (1 - r) ** 1.5 * 0.24
    salvar("sujeira", rgba)


def mancha(nome, textura, tam, semente_forma, recorte_tex):
    """Recorta um pedaço da textura com uma máscara orgânica de borda esfarelada."""
    h, w = tam
    y, x = np.mgrid[0:h, 0:w]
    d = np.sqrt(((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2)
    forma = 1.15 - d + ruido(h, w, w / 7, 3) * 0.22 + ruido(h, w, w / 60, 2) * 0.05
    alfa = np.clip((forma - 0.2) / 0.18, 0, 1)
    # tufos soltos na borda, em grupinhos (não pontos isolados)
    tufos = ndimage.gaussian_filter((ruido(h, w, 6, 1) > 1.6).astype(float), 2) > 0.25
    alfa = np.maximum(alfa, np.clip((forma - 0.1) / 0.06, 0, 1) * tufos * 0.9)
    alfa *= np.clip((1.0 - d) / 0.15, 0, 1)      # nada encosta na borda do quadro (senão aparece um corte reto)
    tex = np.asarray(Image.open(SAIDA / f"{textura}.png").convert("RGB")).astype(float) / 255
    x0, y0 = recorte_tex
    reps = (int(np.ceil((y0 + h) / tex.shape[0])) + 1, int(np.ceil((x0 + w) / tex.shape[1])) + 1, 1)
    pedaco = np.tile(tex, reps)[y0:y0 + h, x0:x0 + w]
    # a borda escurece um pouco, como terra molhada em volta
    pedaco = pedaco * (0.75 + 0.25 * np.clip((forma - 0.2) / 0.4, 0, 1))[..., None]
    rgba = np.dstack([pedaco, alfa])
    salvar(nome, rgba)


def beco():
    """Degradê vertical: opaco em cima (fim do beco, cor da névoa da rua de trás), some embaixo."""
    h = 256
    t = np.linspace(0, 1, h)[:, None]
    rgba = np.zeros((h, 8, 4))
    rgba[..., :3] = [0.05, 0.055, 0.11]
    # escuro de verdade até quase a calçada; só o último trecho clareia (o beco "começa" na rua)
    # opaco no fundo (30%), escurecimento gradual no meio, e o último terço mostra o chão entrando no beco
    # rodada 3: o chão aparece por ~85 px (era ~50) antes de escurecer
    u = np.clip((t - 0.12) / 0.38, 0, 1)
    rgba[..., 3] = 1 - u * u * (3 - 2 * u)
    salvar("beco-escuro", rgba)


def chao_suave(manter=0.56):
    """Puxa cada pixel para a média da vizinhança (com emenda): as pedras ficam, as juntas gritam menos."""
    rgb = np.asarray(Image.open(SAIDA / "chao-paralelepipedo.png").convert("RGB")).astype(np.float32) / 255
    media = ndimage.gaussian_filter(rgb, sigma=(28, 28, 0), mode="wrap")
    out = (media + (rgb - media) * manter) * 0.86   # juntas mais claras deixavam o chão claro demais de noite
    salvar("chao-paralelepipedo-suave", np.dstack([out, np.ones(out.shape[:2], np.float32)]))


def rodape():
    """Faixa vertical: transparente em cima, escura embaixo (pé da parede)."""
    h = 64
    t = np.linspace(0, 1, h)[:, None]
    rgba = np.zeros((h, 8, 4))
    rgba[..., :3] = [0.02, 0.02, 0.04]
    rgba[..., 3] = t ** 1.6 * 0.9
    salvar("rodape", rgba)


def parede_lateral():
    """Faixa horizontal: escura na esquerda, some para a direita (sombra da parede de uma casa no beco)."""
    w, h = 64, 64
    t = np.linspace(0, 1, w)[None, :]
    v = np.linspace(0, 1, h)[:, None]
    rgba = np.zeros((h, w, 4))
    rgba[..., :3] = [0.02, 0.02, 0.04]
    # some para a direita e também para cima (o topo da faixa cai no escuro do beco: sem borda reta)
    # e some embaixo também (antes acabava num corte reto na linha da rua)
    rgba[..., 3] = (1 - t) ** 1.5 * 0.55 * np.clip(v / 0.5, 0, 1) ** 1.5 * np.clip((1 - v) / 0.3, 0, 1) ** 1.2
    salvar("parede-lateral", rgba)


def vinheta():
    w, h = 960, 540
    y, x = np.mgrid[0:h, 0:w]
    d = np.sqrt(((x - w / 2) / (w * 0.62)) ** 2 + ((y - h / 2) / (h * 0.62)) ** 2)
    a = np.clip((d - 0.55) / 0.6, 0, 1) ** 1.5 * 0.55
    rgba = np.zeros((h, w, 4))
    rgba[..., :3] = [0.01, 0.01, 0.04]
    rgba[..., 3] = a
    salvar("vinheta", rgba)


if __name__ == "__main__":
    sombra_contato()
    sujeira()
    for i in range(3):
        mancha(f"musgo-mancha-{i + 1}", "chao-musgo", (900, 1400), i, (i * 400, i * 300))
    for i in range(2):
        mancha(f"grama-mancha-{i + 1}", "chao-musgo", (1500, 2000), i + 5, (300 + i * 500, 200))
    beco()
    chao_suave()
    rodape()
    parede_lateral()
    vinheta()
