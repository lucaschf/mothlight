"""Prepara as peças do Gemini para o Godot (densidade 4K: ~4 px por unidade do jogo).

Lê art/assets/pecas/orig/*.webp e grava em godot/assets/pecas/:
- texturas de chão emendáveis (paralelepípedo, água, musgo) e a faixa da beira do canal;
- sprites recortados do magenta, com as folhas separadas em peças;
- tudo com a correção de cor da bíblia (sem sépia, traço mais fundo).
Uso: python -E art/pecas.py
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = Path(__file__).resolve().parent.parent
ORIG = RAIZ / "art/assets/pecas/orig"
SAIDA = RAIZ / "godot/assets/pecas"
SAIDA.mkdir(parents=True, exist_ok=True)
medidas = {}
CORRIGIR = True   # personagens já vêm com a cor certa; a correção puxa o vinho da capa para o roxo


def ler(nome):
    return np.asarray(Image.open(ORIG / f"{nome}.webp").convert("RGB")).astype(np.float32) / 255


def cor(rgb):
    """Correção da bíblia: tira o sépia de meios-tons e sombras, aprofunda o traço."""
    L = rgb.mean(2, keepdims=True)
    ws = np.clip((0.45 - L) / 0.45, 0, 1)
    wm = np.clip(1 - np.abs(L - 0.55) / 0.3, 0, 1)
    rgb = rgb + wm * np.array([-0.04, 0.01, 0.03]) + ws * np.array([-0.05, 0.01, 0.03])
    L2 = rgb.mean(2, keepdims=True)
    rgb = L2 + (rgb - L2) * 1.05
    rgb = rgb * (1 - 0.35 * ws ** 1.6)
    return np.clip(0.5 + (rgb - 0.5) * 1.05, 0, 1)


def emendavel(rgb, eixos=(0, 1), faixa=0.22):
    """Mistura a imagem com ela mesma deslocada meia volta, só perto das bordas: as bordas passam a casar."""
    h, w = rgb.shape[:2]
    out = rgb.copy()
    for eixo in eixos:
        n = rgb.shape[eixo]
        t = np.abs(np.arange(n) / (n - 1) - 0.5) * 2          # 0 no meio, 1 nas bordas
        peso = np.clip((t - (1 - 2 * faixa)) / (2 * faixa), 0, 1)
        peso = peso * peso * (3 - 2 * peso)
        forma = [1, 1, 1]
        forma[eixo] = n
        peso = peso.reshape(forma)
        out = out * (1 - peso) + np.roll(out, n // 2, axis=eixo) * peso
    return out


def recorte(rgb):
    """Alfa a partir do magenta: quanto mais magenta, mais transparente; tira o rosa das bordas."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    m = np.clip((np.minimum(r, b) - g - 0.18) / 0.42, 0, 1)
    a = 1 - m
    a = ndimage.grey_erosion(a, size=(3, 3)) * 0.5 + a * 0.5
    fundo = np.array([1.0, 0.0, 1.0])
    seguro = np.maximum(a, 0.08)[..., None]
    limpo = (rgb - fundo * (1 - seguro)) / seguro
    # tira o rosa só na borda (onde o alfa não é cheio): no miolo, vinho e roxo são cores de verdade
    borda = (a < 0.98) | (ndimage.grey_erosion(a, size=(5, 5)) < 0.98)
    lim = np.minimum(limpo[..., 0], limpo[..., 2])
    r_ = np.minimum(limpo[..., 0], np.maximum(lim, limpo[..., 1] + 0.12))
    b_ = np.minimum(limpo[..., 2], np.maximum(lim, limpo[..., 1] + 0.18))
    limpo[..., 0] = np.where(borda, r_, limpo[..., 0])
    limpo[..., 2] = np.where(borda, b_, limpo[..., 2])
    return np.clip(limpo, 0, 1), np.clip(a, 0, 1)


def salvar(nome, rgb, a=None, base=None):
    if CORRIGIR:
        rgb = cor(rgb)
    if a is not None:
        ys, xs = np.where(a > 0.04)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        rgb, a = rgb[y0:y1, x0:x1], a[y0:y1, x0:x1]
        img = np.dstack([rgb, a])
        Image.fromarray((img * 255 + 0.5).astype("uint8")).save(SAIDA / f"{nome}.png", optimize=True)
        medidas[nome] = {"w": int(x1 - x0), "h": int(y1 - y0)}
    else:
        Image.fromarray((rgb * 255 + 0.5).astype("uint8")).save(SAIDA / f"{nome}.png", optimize=True)
        medidas[nome] = {"w": rgb.shape[1], "h": rgb.shape[0], "repete": True}
    print(nome, medidas[nome])


def pecas(nome_folha, nomes, min_area=4000):
    """Separa uma folha em peças pelos blocos conectados, na ordem de leitura (linhas, depois colunas)."""
    rgb, a = recorte(ler(nome_folha))
    rot, n = ndimage.label(ndimage.binary_dilation(a > 0.3, iterations=6))
    caixas = []
    for i, sl in enumerate(ndimage.find_objects(rot)):
        area = (rot[sl] == i + 1).sum()
        if area >= min_area:
            caixas.append((sl, i + 1))
    # agrupa em linhas pelo centro vertical
    caixas.sort(key=lambda c: (c[0][0].start + c[0][0].stop) / 2)
    linhas, atual = [], []
    for c in caixas:
        cy = (c[0][0].start + c[0][0].stop) / 2
        if atual and cy - (atual[-1][0][0].start + atual[-1][0][0].stop) / 2 > rgb.shape[0] * 0.12:
            linhas.append(atual)
            atual = []
        atual.append(c)
    linhas.append(atual)
    ordem = [c for linha in linhas for c in sorted(linha, key=lambda c: c[0][1].start)]
    print(nome_folha, len(ordem), "peças")
    for (sl, i), nome in zip(ordem, nomes):
        if nome:
            mascara = (rot[sl] == i)
            salvar(nome, rgb[sl], a[sl] * mascara)


# chão
for n in ("paralelepipedo", "agua", "musgo"):
    salvar(f"chao-{n}", emendavel(ler(f"pecas-{n}")))

# beira do canal: só a faixa sem magenta, emendável na horizontal
rgb = ler("pecas-beira-canal")
_, a = recorte(rgb)
linhas = np.where(a.mean(1) > 0.97)[0]
faixa = rgb[linhas.min() + 40:linhas.max() + 1, 8:-8]
salvar("beira-canal", emendavel(faixa, eixos=(1,)))
# margem de lá do canal: só a fileira de pedras de cima, virada (a borda fica do lado da água)
salvar("beira-sul", emendavel(faixa[:200][::-1], eixos=(1,)))

def paralela(rgb, a):
    """A ponte do Gemini abre para baixo (trapézio, lê como rampa): cada linha é esticada até as laterais
    ficarem paralelas, com a largura de cima. As bordas são ajustadas por reta, sem contar os postes que saem."""
    h, w = a.shape
    cheio = a > 0.5
    ys = np.arange(h)
    tem = cheio.any(1)
    esq = np.where(tem, cheio.argmax(1), 0).astype(float)
    dir_ = np.where(tem, w - 1 - cheio[:, ::-1].argmax(1), w - 1).astype(float)
    sel = (ys > h * 0.1) & (ys < h * 0.9) & tem
    retas = []
    for borda, fora in ((esq, -1), (dir_, 1)):
        yy, xx = ys[sel], borda[sel]
        for _ in range(4):                     # tira os postes (ficam para fora) e refaz a reta
            k, c = np.polyfit(yy, xx, 1)
            res = (xx - (k * yy + c)) * fora
            ok = res < 6
            yy, xx = yy[ok], xx[ok]
        retas.append((k, c))
    (k0, c0), (k1, c1) = retas
    l, rr = k0 * ys + c0, k1 * ys + c1
    L, R = l[0], rr[0]
    x = np.arange(w, dtype=np.float32)
    out_rgb, out_a = np.empty_like(rgb), np.empty_like(a)
    for y in range(h):
        src = l[y] + (x - L) * (rr[y] - l[y]) / (R - L)
        for ch in range(3):
            out_rgb[y, :, ch] = np.interp(src, x, rgb[y, :, ch])
        out_a[y] = np.interp(src, x, a[y], left=0, right=0)
    print("ponte: largura", round(rr[-1] - l[-1]), "->", round(R - L), "embaixo")
    return out_rgb, out_a


# peças inteiras (fonte e ponte: segunda versão, com a perspectiva das críticas; as primeiras ficam em orig/)
for orig, nome in [("ponte-2", "ponte"), ("biblioteca", "biblioteca"), ("botica", "botica"),
                   ("torre-2", "torre"), ("fonte-2", "fonte"), ("casa-azul-porta", "casa-azul-teste")]:
    rgb, a = recorte(ler(f"pecas-{orig}"))
    if nome == "ponte":
        rgb, a = paralela(rgb, a)
    salvar(nome, rgb, a)

pecas("pecas-postes", ["poste-apagado", "poste-aceso"])
pecas("pecas-casas", ["casa-azul", "casa-pedra", "casa-enxaimel"])
pecas("pecas-objetos", [None, None, None, "barril", "caixotes", "banco", "gancho", "carrinho", "vasos"])
# barril e caixotes de novo, com o tampo visto a 0,55 como a fonte (rodada 2 de perspectiva); substituem os de cima
pecas("pecas-objetos-2", ["barril", "caixotes"])
pecas("pecas-capitulo-2", ["barraca", "fogareiro-apagado", "fogareiro-aceso", "casca-bergamota", "hortela", "pote-mel"])
pecas("pecas-detalhes-chao", ["poca-1", "poca-2", "poca-3", "poca-4", "mato-1", "mato-2", "mato-3", "mato-4",
                              "folhas", "tabua", "pedras", "cogumelos"], min_area=15000)

(SAIDA / "medidas.json").write_text(json.dumps(medidas, indent=1), encoding="utf-8")


# ---------- personagens ----------
def folha_caminhada(nome_folha):
    """Separa os 12 quadros (4 colunas x 3 linhas) pelos blocos conectados."""
    rgb, a = recorte(ler(nome_folha))
    rot, n = ndimage.label(ndimage.binary_dilation(a > 0.3, iterations=10))
    blocos = [(sl, i + 1) for i, sl in enumerate(ndimage.find_objects(rot)) if (rot[sl] == i + 1).sum() > 20000]
    blocos.sort(key=lambda b: (b[0][0].start + b[0][0].stop) / 2)
    assert len(blocos) == 12, (nome_folha, len(blocos))
    quadros = []
    for linha in range(3):
        for sl, i in sorted(blocos[linha * 4:linha * 4 + 4], key=lambda b: b[0][1].start):
            m = rot[sl] == i
            qa = a[sl] * m
            ys, xs = np.where(qa > 0.3)
            pes = xs[ys > ys.max() - (ys.max() - ys.min()) * 0.12]
            quadros.append((rgb[sl], qa, pes.mean(), ys.max()))
    return quadros


def montar_caminhada(folhas):
    todas = [folha_caminhada(f) for f in folhas]
    esq = max(q[2] for qs in todas for q in qs)
    dir_ = max(q[1].shape[1] - q[2] for qs in todas for q in qs)
    alto = max(q[3] for qs in todas for q in qs)
    cw, ch = int(esq + dir_) + 16, int(alto) + 16
    for folha, qs in zip(folhas, todas):
        img = np.zeros((ch * 3, cw * 4, 4))
        for k, (c, qa, px, base) in enumerate(qs):
            lin, col = divmod(k, 4)
            x0 = int(col * cw + 8 + esq - px)
            y0 = int(lin * ch + 8 + alto - base)
            h, w = qa.shape
            alvo = img[y0:y0 + h, x0:x0 + w]
            alvo[..., :3] = np.where(qa[..., None] > 0, c, alvo[..., :3])
            alvo[..., 3] = np.maximum(alvo[..., 3], qa)
        nome = folha.replace("pecas-", "")
        Image.fromarray((img * 255 + 0.5).astype("uint8")).save(SAIDA / f"{nome}.png", optimize=True)
        medidas[nome] = {"w": cw * 4, "h": ch * 3, "quadro": [cw, ch], "pes_y": int(8 + alto)}
        print(nome, medidas[nome])


CORRIGIR = False


def quadros_da_grade(nome_folha, cols, rows):
    """Separa uma folha de cols x rows quadros. Pedaços soltos (ponta de antena, faísca) vão para o quadro mais perto."""
    rgb, a = recorte(ler(nome_folha))
    rot, n = ndimage.label(ndimage.binary_dilation(a > 0.3, iterations=3))
    objs = ndimage.find_objects(rot)
    areas = ndimage.sum(np.ones_like(rot), rot, range(1, n + 1))
    centros = ndimage.center_of_mass(np.ones_like(rot), rot, range(1, n + 1))
    grandes = sorted(range(n), key=lambda i: -areas[i])[:cols * rows]
    grandes.sort(key=lambda i: centros[i][0])
    linhas = [sorted(grandes[r * cols:(r + 1) * cols], key=lambda i: centros[i][1]) for r in range(rows)]
    dono = {}
    for i in range(n):
        if i in grandes or areas[i] < 30:
            dono[i] = i
            continue
        cy, cx = centros[i]
        dono[i] = min(grandes, key=lambda g: (centros[g][0] - cy) ** 2 + (centros[g][1] - cx) ** 2)
    quadros = []
    for linha in linhas:
        for g in linha:
            membros = [i for i in range(n) if dono[i] == g]
            m = np.isin(rot, [i + 1 for i in membros])
            ys, xs = np.where(m)
            sl = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
            qa = a[sl] * m[sl]
            quadros.append((rgb[sl], qa))
    return quadros


def _medir(rgb, qa):
    ys, xs = np.where(qa > 0.3)
    base = ys.max()
    pes = xs[ys > base - (base - ys.min()) * 0.1].mean()
    # vidro do lampião: amarelo quente; pega o ponto de maior densidade (asas e pelo são creme, não passam)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    vidro = ((r > 0.9) & (g > 0.68) & (g < 0.95) & (b < 0.62) & (r - b > 0.38) & (qa > 0.5)).astype(float)
    q = ndimage.uniform_filter(vidro, 21)
    ly, lx = np.unravel_index(q.argmax(), q.shape)
    lamp = [float(lx - pes), float(ly - base)] if q.max() >= 0.18 else None
    return pes, base, ys.max() - ys.min(), lamp


def montar_grade(folhas, altura_alvo=None):
    """folhas: [(folha, nome, cols, rows, linha_de_referência)]. Todas saem com o mesmo tamanho de personagem
    (medido na linha de referência, de frente), quadros alinhados pelos pés, e com o lampião medido em cada quadro."""
    from PIL import Image as _I
    for item in folhas:
        folha, nome, cols, rows, ref = item[:5]
        qs = quadros_da_grade(folha, cols, rows)
        if len(item) > 5:
            # troca uma linha inteira por outra folha (ex.: a vista de lado com as pernas alternando de verdade),
            # com a altura igualada à da linha que sai
            linha, outra, ocols, orows, olinha = item[5]
            novos_q = quadros_da_grade(outra, ocols, orows)[olinha * ocols:(olinha + 1) * ocols]
            h_velha = float(np.median([_medir(*q)[2] for q in qs[linha * cols:(linha + 1) * cols]]))
            h_nova = float(np.median([_medir(*q)[2] for q in novos_q]))
            fe = h_velha / h_nova
            trocados = []
            for c, qa in novos_q:
                h, w = qa.shape
                rgba = np.dstack([c, qa])
                rgba = np.asarray(Image.fromarray((rgba * 255).astype("uint8")).resize(
                    (max(1, round(w * fe)), max(1, round(h * fe))), Image.LANCZOS)).astype(np.float32) / 255
                trocados.append((rgba[..., :3], rgba[..., 3]))
            qs[linha * cols:(linha + 1) * cols] = trocados
        alturas = [_medir(*q)[2] for q in qs[ref * cols:(ref + 1) * cols]]
        h_ref = float(np.median(alturas))
        altura_alvo = altura_alvo or h_ref
        f = altura_alvo / h_ref
        novos = []
        for c, qa in qs:
            h, w = qa.shape
            nw, nh = max(1, round(w * f)), max(1, round(h * f))
            rgba = np.dstack([c, qa])
            rgba = np.asarray(_I.fromarray((rgba * 255).astype("uint8")).resize((nw, nh), _I.LANCZOS)).astype(np.float32) / 255
            novos.append((rgba[..., :3], rgba[..., 3]))
        med = [_medir(c, qa) for c, qa in novos]
        esq = max(m[0] for m in med)
        dir_ = max(q[1].shape[1] - m[0] for q, m in zip(novos, med))
        alto = max(m[1] for m in med)
        cw, ch = int(esq + dir_) + 16, int(alto) + 16
        img = np.zeros((ch * rows, cw * cols, 4))
        lamps = []
        for k, ((c, qa), (px, base, _, lamp)) in enumerate(zip(novos, med)):
            lin, col = divmod(k, cols)
            x0 = int(col * cw + 8 + esq - px)
            y0 = int(lin * ch + 8 + alto - base)
            h, w = qa.shape
            alvo = img[y0:y0 + h, x0:x0 + w]
            alvo[..., :3] = np.where(qa[..., None] > 0, c, alvo[..., :3])
            alvo[..., 3] = np.maximum(alvo[..., 3], qa)
            lamps.append(lamp)
        Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype("uint8")).save(SAIDA / f"{nome}.png", optimize=True)
        medidas[nome] = {"w": cw * cols, "h": ch * rows, "quadro": [cw, ch], "grade": [cols, rows],
                         "pes_y": int(8 + alto), "pes_x": int(8 + esq), "altura_personagem": round(altura_alvo), "lampiao": lamps}
        print(nome, cw, ch, "altura", round(altura_alvo), "lampião em", sum(l is not None for l in lamps), "de", len(lamps))
    return altura_alvo


alvo = montar_grade([("pecas-lume-8", "lume-8", 8, 3, 0, (1, "pecas-lume-lado", 8, 2, 0))])
montar_grade([("pecas-lume-maos-8", "lume-maos-8", 8, 3, 0, (1, "pecas-lume-lado", 8, 2, 1)),
              ("pecas-lume-acoes", "lume-acoes", 4, 3, 1),
              ("pecas-lume-asas-maos", "lume-asas-maos", 4, 3, 1),
              ("pecas-lume-asas-costas", "lume-asas-costas", 4, 2, 0),
              ("pecas-lume-pulo", "lume-pulo", 4, 1, 0)], alvo)        # modo plataforma: agachar, subir, alto, cair
pecas("pecas-moradoras", ["espiral", "bergamota", "tique"])
pecas("pecas-telhados", [f"telhado-{i}" for i in range(1, 7)])   # rua de trás (fundo em parallax)
# a fumaça da chaminé do telhado-6 era rosada e o recorte do magenta a deixou verde: sai
_t6 = np.asarray(Image.open(SAIDA / "telhado-6.png")).astype(int).copy()
_h, _w = _t6.shape[:2]
_fumo = (_t6[..., 1] > _t6[..., 0] + 25) & (_t6[..., 1] > _t6[..., 2])
_fumo[int(_h * 0.35):] = False
_fumo[:, :int(_w * 0.6)] = False
_t6[_fumo, 3] = 0
Image.fromarray(_t6.astype("uint8")).save(SAIDA / "telhado-6.png", optimize=True)
# modo plataforma: peças vistas de lado (a fonte da praça é vista de cima)
pecas("pecas-lado", ["fonte-lado", "beiral", "quina-canal", "muro-canal-arco", "", "muro-baixo"])   # a ponte de pedra fica de fora
pecas("pecas-sombras", ["sombra", "sombra-grudenta", "sombra-leitora", "mariposa"])
salvar("lampiao", *recorte(ler("pecas-lampiao")))
pecas("pecas-hud", ["brasa-acesa", "brasa-apagada", "pegada", "medidor-oleo"])


def recolorir(nome, regra):
    """O magenta do fundo vaza nas partes translúcidas (vidro, brilhos): refaz a cor delas sem tocar no contorno."""
    caminho = SAIDA / f"{nome}.png"
    x = np.asarray(Image.open(caminho)).astype(np.float32) / 255
    rgb, a = x[..., :3], x[..., 3]
    luz = rgb @ np.array([0.3, 0.55, 0.15])
    rgb[:] = regra(rgb, a, luz)
    Image.fromarray((x * 255 + 0.5).astype("uint8")).save(caminho, optimize=True)


def _so_translucido(nova):
    return lambda rgb, a, luz: np.where((a < 0.97)[..., None], nova(rgb, luz), rgb)


# vidro do medidor: cinza azulado neutro
def _vidro(rgb, a, luz):
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    vazou = (a < 0.97) | (np.minimum(r, b) - g > 0.03) | ((g - r > 0.01) & (g > b))   # lilás ou verde: não existe no latão
    return np.where(vazou[..., None], np.clip(luz[..., None] * np.array([0.92, 0.97, 1.05]), 0, 1), rgb)


recolorir("medidor-oleo", _vidro)
# brilho em volta da brasa acesa: laranja quente em vez do verde que sobrou do recorte
recolorir("brasa-acesa", _so_translucido(lambda rgb, luz: np.broadcast_to([1.0, 0.6, 0.24], rgb.shape)))
# pegada inteira em azul fantasma, guiada pela luz de cada ponto
recolorir("pegada", lambda rgb, a, luz: np.clip(0.25 + luz[..., None] * 0.85, 0, 1) * np.array([0.8, 0.87, 1.0]))
(SAIDA / "medidas.json").write_text(json.dumps(medidas, indent=1), encoding="utf-8")


# ---------- dados dos quadros da Lume para o Godot (um .gd, para não depender de JSON na exportação) ----------
def _gd(v):
    if v is None:
        return "null"
    if isinstance(v, (list, tuple)):
        return "[" + ", ".join(_gd(x) for x in v) + "]"
    if isinstance(v, float):
        return f"{v:.1f}"
    return str(v)


linhas = ["## Gerado por art/pecas.py: tamanho, pés e lampião de cada quadro das folhas da Lume. Não edite à mão.",
          "extends RefCounted", "", "const FOLHAS := {"]
for nome in ["lume-8", "lume-maos-8", "lume-acoes", "lume-asas-maos", "lume-asas-costas", "lume-pulo"]:
    d = medidas[nome]
    linhas.append(f'\t"{nome}": {{"quadro": {_gd(d["quadro"])}, "grade": {_gd(d["grade"])}, '
                  f'"pes": {_gd([d["pes_x"], d["pes_y"]])}, "lampiao": {_gd(d["lampiao"])}}},')
linhas += ["}", f"const ALTURA_PERSONAGEM := {medidas['lume-8']['altura_personagem']}.0", ""]
(Path(__file__).resolve().parent.parent / "godot" / "scripts" / "lume_quadros.gd").write_text("\n".join(linhas), encoding="utf-8")


def apagar_ponteiros():
    """Tira os ponteiros pintados do relógio da torre: o capítulo 3 desenha ponteiros que andam.
    O Gemini redesenhou o mesmo mostrador sem ponteiros (art/assets/orig/relogio-sem-ponteiros.png,
    a partir do recorte 220..740 x 1170..1690 da torre); aqui só o disco dele entra na peça."""
    caminho = SAIDA / "torre.png"
    torre = Image.open(caminho).convert("RGBA")
    limpo = Image.open(RAIZ / "art/assets/orig/relogio-sem-ponteiros.png").convert("RGBA").resize((520, 520), Image.LANCZOS)
    yy, xx = np.mgrid[0:520, 0:520]
    r = np.hypot(xx - 263, yy - 263)
    alfa = np.clip((212 - r) / 8, 0, 1)             # disco do mostrador, borda suave antes do aro
    limpo.putalpha(Image.fromarray((alfa * 255).astype(np.uint8)))
    torre.alpha_composite(limpo, (220, 1170))
    torre.save(caminho)
    print("torre: ponteiros apagados")

apagar_ponteiros()


def painel_menu():
    """Painel do menu de pausa (Gemini, art/assets/orig/painel-menu.png, fundo magenta).
    A moldura vira nine-patch sem o enfeite do topo; a lanterna pendurada sai numa peça própria,
    desenhada por cima sem esticar."""
    im = np.asarray(Image.open(RAIZ / "art/assets/orig/painel-menu.png").convert("RGB")).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    alfa = np.clip(1 - (np.minimum(r, b) - g - 40) / 60, 0, 1)
    rgba = np.dstack([im, alfa * 255]).astype(np.uint8)
    lanterna = rgba[150:520, 720:1030].copy()
    yy, xx = np.mgrid[0:lanterna.shape[0], 0:lanterna.shape[1]]
    # embaixo do friso, o fundo escuro some (só fica a lanterna e o brilho dela); as bordas esmaecem
    fundo = np.array([21, 18, 28], np.float32)
    dif = np.abs(lanterna[..., :3].astype(np.float32) - fundo).max(axis=2)
    corpo = np.where(yy < 142, 1.0, np.clip((dif - 16.0) / 30.0, 0, 1))
    raio = np.hypot(xx - 155.0, (yy - 255.0) * 0.8)
    corpo = np.where(yy < 142, corpo, corpo * np.clip((150.0 - raio) / 70.0, 0, 1))   # o brilho some em roda
    borda = np.minimum.reduce([xx / 50.0, (lanterna.shape[1] - 1 - xx) / 50.0, (lanterna.shape[0] - 1 - yy) / 50.0, np.ones_like(xx, float)])
    lanterna[..., 3] = (lanterna[..., 3] * corpo * np.clip(borda, 0, 1)).astype(np.uint8)
    moldura = rgba.copy()
    moldura[140:292, 720:1030] = rgba[140:292, 410:720]          # topo liso no lugar do enfeite
    moldura[292:560, 720:1030] = rgba[1000:1268, 720:1030]       # fundo sem o brilho da lanterna
    moldura = moldura[156:2171, 163:1589]
    Image.fromarray(moldura).resize((428, 605), Image.LANCZOS).save(SAIDA / "painel-menu.png")
    Image.fromarray(lanterna).resize((93, 111), Image.LANCZOS).save(SAIDA / "painel-menu-lanterna.png")
    print("painel do menu: ok")


painel_menu()
