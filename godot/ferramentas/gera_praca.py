"""Gera scenes/praca.tscn com as peças de assets/pecas (densidade 4K: ~4 px de textura por unidade).

A cena gerada é o ponto de partida: depois dá para mover, trocar e acrescentar peças direto no editor do Godot.
Rodar de novo apaga as mudanças feitas no editor.
Uso: python -E ferramentas/gera_praca.py
"""
import json
import math
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
M = json.loads((RAIZ / "assets/pecas/medidas.json").read_text(encoding="utf-8"))
W, H = 2400, 2000
RUA_BASE = 700          # base das fachadas do norte
BEIRA_Y = 930           # topo das pedras da margem de cá
AGUA_Y0, AGUA_Y1 = 1060, 1212
PRACA_Y = 1240          # começo da praça do sul
PONTES = [500, 1700]    # x da esquerda de cada ponte
ESC_PONTE = 0.13

ext, sub, nos = [], [], []
paredes, agua, sombras, luzes = [], [], [], []
contatos = []           # (centro x, base, largura, altura da sombra) de cada coisa que toca o chão


def recurso(tipo, caminho):
    for linha in ext:
        if f'path="{caminho}"' in linha:
            return int(linha.split('id="')[1].split('"')[0])
    ext.append(f'[ext_resource type="{tipo}" path="{caminho}" id="{len(ext) + 1}"]')
    return len(ext)


def tex(nome):
    return recurso("Texture2D", f"res://assets/pecas/{nome}.png")


def sub_rec(tipo, corpo):
    i = f"s{len(sub)}"
    sub.append(f'[sub_resource type="{tipo}" id="{i}"]\n{corpo}')
    return i


def no(nome, tipo, pai, **props):
    cab = f'[node name="{nome}" type="{tipo}" parent="{pai}"]' if pai else f'[node name="{nome}" type="{tipo}"]'
    nos.append("\n".join([cab] + [f"{k.replace('__', '/')} = {v}" for k, v in props.items()]))


def instancia(nome, pai, cena, **props):
    nos.append("\n".join([f'[node name="{nome}" parent="{pai}" instance=ExtResource("{cena}")]']
                         + [f"{k} = {v}" for k, v in props.items()]))


def v2(x, y):
    return f"Vector2({x:.5g}, {y:.5g})"


def tamanho(peca, esc):
    return M[peca]["w"] * esc, M[peca]["h"] * esc


def elipse(cx, cy, rx, ry, n=24):
    return [(cx + rx * math.cos(2 * math.pi * k / n), cy + ry * math.sin(2 * math.pi * k / n)) for k in range(n)]


def em_pe(nome, peca, x, base, esc, pai="Mundo", flip=False, colisao=None, sombra=None, contato=True, **extra):
    """Sprite em pé com a base em (x, base); x é a borda esquerda. colisao/sombra em fração da largura e altura."""
    w, h = tamanho(peca, esc)
    props = dict(light_mask="2", position=v2(x, base), scale=v2(esc, esc), texture=f'ExtResource("{tex(peca)}")',
                 centered="false", offset=v2(0, -M[peca]["h"]))
    if flip:
        props["flip_h"] = "true"
    props.update(extra)
    no(nome, "Sprite2D", pai, **props)
    if contato and pai == "Mundo":
        contatos.append((x + w / 2, base, w, min(48.0, max(10.0, w * 0.22))))
        if base != RUA_BASE:
            # apoio: uma segunda sombra estreita e forte colada na base (a larga sozinha deixava tudo flutuando)
            contatos.append((x + w / 2, base + 1, w * 0.78, min(16.0, max(6.0, w * 0.07)), "0.95"))
    if colisao:
        fx0, fx1, alto = colisao
        paredes.append((x + w * fx0, base - alto, w * (fx1 - fx0), alto))
    if sombra:
        # elipse do pé da coisa, um pouco para dentro do desenho: sem quinas, a sombra não ganha borda reta
        fx0, fx1, alto = sombra
        cx, cy = x + w * (fx0 + fx1) / 2, base - alto / 2 - 3
        rx, ry = w * (fx1 - fx0) / 2 * 0.9, alto / 2 * 0.85
        sombras.append(elipse(cx, cy, rx, ry))
    return w, h


def chao_repetido(nome, peca, x, y, w, h, esc, pai=".", esc_y=None):
    """Faixa de chão que repete a textura (Sprite2D com região). esc_y < esc achata o desenho (chão visto de cima a 3/4)."""
    esc_y = esc if esc_y is None else esc_y
    # Polygon2D: uv = (ponto + deslocamento) * escala_da_textura; a faixa começa no topo da textura em y
    no(nome, "Polygon2D", pai, texture=f'ExtResource("{tex(peca)}")', texture_repeat="2",
       texture_offset=v2(-x, -y), texture_scale=v2(1 / esc, 1 / esc_y),
       polygon=f"PackedVector2Array({x}, {y}, {x + w}, {y}, {x + w}, {y + h:.1f}, {x}, {y + h:.1f})")


def mancha(nome, peca, pts, densidade=4.0):
    pol = ", ".join(f"{x}, {y}" for x, y in pts)
    no(nome, "Polygon2D", "Chao", texture=f'ExtResource("{tex(peca)}")', texture_repeat="2",
       texture_scale=v2(densidade, densidade), polygon=f"PackedVector2Array({pol})")


def mancha_suave(nome, peca, cx, cy, esc, flip=False, pai="Chao"):
    """Mancha de musgo ou grama com borda esfarelada (textura de art/ambiente.py)."""
    no(nome, "Sprite2D", pai, texture=f'ExtResource("{tex(peca)}")', position=v2(cx, cy), scale=v2(-esc if flip else esc, esc))


def decalque(nome, peca, cx, cy, esc):
    w, h = tamanho(peca, esc)
    no(nome, "Sprite2D", "Chao", texture=f'ExtResource("{tex(peca)}")', position=v2(cx, cy), scale=v2(esc, esc))


script = recurso("Script", "res://scripts/praca.gd")
cena_lume = recurso("PackedScene", "res://scenes/lume.tscn")
cena_sombra = recurso("PackedScene", "res://scenes/sombra.tscn")
cena_gancho = recurso("PackedScene", "res://scenes/gancho.tscn")
cena_hud = recurso("PackedScene", "res://scenes/hud.tscn")
script_luzes = recurso("Script", "res://scripts/luzes_fixas.gd")

no("Praca", "Node2D", None, script=f'ExtResource("{script}")', metadata__tamanho=v2(W, H))
no("Noite", "CanvasModulate", ".", color="Color(0.15, 0.18, 0.31, 1)")

# ---------- fundo em parallax: céu, telhados longe e a rua de trás (desenhado antes do chão, que o cobre) ----------
script_parallax = recurso("Script", "res://scripts/parallax.gd")
no("Fundo", "Node2D", ".")
FX0, FX1 = -450, W + 450
no("Ceu", "Node2D", "Fundo", script=f'ExtResource("{script_parallax}")', fator="0.05")
_ceu = [(-400, "0.04, 0.05, 0.1"), (330, "0.13, 0.15, 0.25"), (470, "0.2, 0.23, 0.34"), (RUA_BASE - 160, "0.05, 0.055, 0.11"), (RUA_BASE, "0.05, 0.055, 0.11")]
for i in range(len(_ceu) - 1):
    (y0, c0), (y1, c1) = _ceu[i], _ceu[i + 1]
    no(f"Faixa{i}", "Polygon2D", "Fundo/Ceu", polygon=f"PackedVector2Array({FX0}, {y0}, {FX1}, {y0}, {FX1}, {y1}, {FX0}, {y1})",
       vertex_colors=f"PackedColorArray({c0}, 1, {c0}, 1, {c1}, 1, {c1}, 1)")
TELHADOS = [p for p in ["telhado-1", "telhado-2", "telhado-3", "telhado-4", "telhado-5", "telhado-6"] if p in M]
PECAS_FUNDO = TELHADOS or ["casa-enxaimel", "casa-pedra", "casa-azul"]


def fileira(camada, fator, base, esc, cor, semente, alturas):
    """Uma fileira de telhados de ponta a ponta, com as bases afundando numa névoa escura."""
    no(camada, "Node2D", "Fundo", script=f'ExtResource("{script_parallax}")', fator=str(fator), modulate=f"Color({cor}, 1)")
    x, i = FX0, 0
    while x < FX1:
        peca = PECAS_FUNDO[(i * 5 + semente) % len(PECAS_FUNDO)]
        w, _ = tamanho(peca, esc)
        no(f"T{i}", "Sprite2D", f"Fundo/{camada}", position=v2(x, base - alturas[i % len(alturas)]), scale=v2(esc, esc),
           texture=f'ExtResource("{tex(peca)}")', centered="false", offset=v2(0, -M[peca]["h"]),
           flip_h="true" if (i + semente) % 3 == 1 else "false")
        x += w * 0.9
        i += 1
    # névoa: a parte de baixo das casas some no escuro do beco
    # névoa: a parte de baixo das peças (cortada reto) some, e termina na cor do fim do beco
    c = ", ".join(f"{float(a) / float(m):.3f}" for a, m in zip(NEVOA_FUNDO.split(", "), cor.split(", ")))
    no("Nevoa", "Polygon2D", f"Fundo/{camada}", polygon=f"PackedVector2Array({FX0}, {base - 120}, {FX1}, {base - 120}, {FX1}, {base - 10}, {FX0}, {base - 10})",
       vertex_colors=f"PackedColorArray({c}, 0, {c}, 0, {c}, 1, {c}, 1)")
    # véu frio por cima da fileira inteira: menos contraste, a distância vira ar
    v = ", ".join(f"{float(a) / float(m):.3f}" for a, m in zip(VEU_FUNDO.split(", "), cor.split(", ")))
    no("Veu", "Polygon2D", f"Fundo/{camada}", polygon=f"PackedVector2Array({FX0}, {base - 700}, {FX1}, {base - 700}, {FX1}, {base}, {FX0}, {base})",
       color=f"Color({v}, {VEU_ALFA[camada]})")
    no("NevoaBaixo", "Polygon2D", f"Fundo/{camada}", polygon=f"PackedVector2Array({FX0}, {base - 10}, {FX1}, {base - 10}, {FX1}, {base + 600}, {FX0}, {base + 600})",
       color=f"Color({c}, 1)")


VEU_FUNDO = "0.157, 0.208, 0.282"   # #283548
VEU_ALFA = {"Longe": 0.65, "Perto": 0.45}
NEVOA_FUNDO = "0.05, 0.055, 0.11"   # mesma cor do fim do beco (Chao/Beco), já com o tom de cada fileira descontado
# rodada 3: telhados do fundo ~12% mais claros (à noite sumiam); o véu continua
fileira("Longe", 0.2, RUA_BASE - 250, 0.2 if TELHADOS else 0.17, "0.34, 0.38, 0.56", 2, [0, 30, 12, 40])
fileira("Perto", 0.4, RUA_BASE - 140, 0.3 if TELHADOS else 0.26, "0.56, 0.6, 0.78", 0, [0, 18, 6, 26])

# ---------- chão ----------
no("Chao", "Node2D", ".")
# calçamento: pedras 25% menores e achatadas 20% na vertical, juntas menos contrastadas (críticas de perspectiva)
CALCADA = "chao-paralelepipedo-suave" if "chao-paralelepipedo-suave" in M else "chao-paralelepipedo"
CALC_X, CALC_Y = 0.75 / 8, 0.75 * 0.8 / 8
chao_repetido("Rua", CALCADA, 0, RUA_BASE - 170, W, BEIRA_Y + 20 - (RUA_BASE - 170), CALC_X, "Chao", CALC_Y)
# o calçamento entra nos becos entre as casas e some no escuro, da cor da névoa da rua de trás (sem linha reta)
NEVOA = "0.05, 0.055, 0.11"
no("Beco", "Sprite2D", "Chao", texture=f'ExtResource("{tex("beco-escuro")}")', centered="false",
   position=v2(0, RUA_BASE - 172), scale=v2(W / 8, 175 / 256))
# fim do beco: uma parede em penumbra (um pouco mais clara em cima) em vez de preto chapado; as fachadas cobrem o resto
no("FundoBeco", "Polygon2D", "Chao", polygon=f"PackedVector2Array(0, {RUA_BASE - 172}, {W}, {RUA_BASE - 172}, {W}, {RUA_BASE - 118}, 0, {RUA_BASE - 118})",
   vertex_colors="PackedColorArray(0.13, 0.14, 0.21, 1, 0.13, 0.14, 0.21, 1, 0.05, 0.055, 0.11, 0, 0.05, 0.055, 0.11, 0)")
chao_repetido("Praca", CALCADA, 0, PRACA_Y - 10, W, H - PRACA_Y + 10, CALC_X, "Chao", CALC_Y)
no("Agua", "Polygon2D", "Chao", texture=f'ExtResource("{tex("chao-agua")}")', texture_repeat="2",
   texture_scale=v2(4, 4), polygon=f"PackedVector2Array(0, {AGUA_Y0 - 30}, {W}, {AGUA_Y0 - 30}, {W}, {AGUA_Y1 + 10}, 0, {AGUA_Y1 + 10})")
chao_repetido("BeiraNorte", "beira-canal", 0, BEIRA_Y, W, M["beira-canal"]["h"] * 0.16, 0.16, "Chao")
chao_repetido("BeiraSul", "beira-sul", 0, AGUA_Y1, W, M["beira-sul"]["h"] * 0.16, 0.16, "Chao")
# linha d'água: o pé do muro escurece e a água logo abaixo fica na sombra dele (o canal ganha fundo)
_pe_muro = BEIRA_Y + M["beira-canal"]["h"] * 0.16
no("PeDoMuro", "Sprite2D", "Chao", texture=f'ExtResource("{tex("rodape")}")', centered="false",
   position=v2(0, _pe_muro - 18), scale=v2(W / 8, 18 / 64))
no("SombraNaAgua", "Sprite2D", "Chao", texture=f'ExtResource("{tex("rodape")}")', centered="false", flip_v="true",
   position=v2(0, _pe_muro - 1), scale=v2(W / 8, 22 / 64), modulate="Color(1, 1, 1, 0.8)")
# musgo e grama com a borda esfarelada (antes eram polígonos de borda reta)
for i, (p, cx, cy, e, fl) in enumerate([("grama-mancha-1", 170, 1400, 0.24, False), ("grama-mancha-2", 2230, 1420, 0.24, True),
                                         ("grama-mancha-1", 300, 1890, 0.27, True), ("musgo-mancha-1", 1380, 800, 0.12, False),
                                         ("musgo-mancha-2", 420, 735, 0.11, False), ("musgo-mancha-3", 1900, 745, 0.1, True),
                                         ("musgo-mancha-2", 900, 1265, 0.1, True), ("musgo-mancha-3", 2150, 1960, 0.12, False),
                                         ("musgo-mancha-1", 60, 1040 - 120, 0.09, True)]):
    mancha_suave(f"Musgo{i}", p, cx, cy, e, fl)
for i, x in enumerate(PONTES):
    w, h = tamanho("ponte", ESC_PONTE)
    # sombra da ponte na água (antes do tabuleiro): faixa escura e bordas que somem para os lados
    no(f"PonteSombra{i}", "Polygon2D", "Chao", color="Color(0.02, 0.03, 0.05, 0.5)",
       polygon=f"PackedVector2Array({x + 4}, {AGUA_Y0}, {x + w - 4}, {AGUA_Y0}, {x + w - 4}, {AGUA_Y1}, {x + 4}, {AGUA_Y1})")
    for lado, px, flip in (("D", x + w - 4, False), ("E", x + 4 - 14, True)):
        no(f"PonteSombra{i}{lado}", "Sprite2D", "Chao", texture=f'ExtResource("{tex("parede-lateral")}")', centered="false",
           flip_h="true" if flip else "false", position=v2(px, AGUA_Y0 - (AGUA_Y1 - AGUA_Y0)), scale=v2(14 / 64, 2 * (AGUA_Y1 - AGUA_Y0) / 64),
           modulate="Color(1, 1, 1, 0.6)")
    no(f"Ponte{i}", "Sprite2D", "Chao", texture=f'ExtResource("{tex("ponte")}")', centered="false",
       position=v2(x, BEIRA_Y - 8), scale=v2(ESC_PONTE, ESC_PONTE))
    paredes += [(x, AGUA_Y0 - 70, 20, AGUA_Y1 - AGUA_Y0 + 80), (x + w - 20, AGUA_Y0 - 70, 20, AGUA_Y1 - AGUA_Y0 + 80)]
    # onde a madeira pousa na pedra de cada cabeceira: uma linha de contato (a ponte apoia, não flutua)
    for j, fy, flip in ((0, 0.075, True), (1, 0.915, True)):
        no(f"PonteApoio{i}{j}", "Sprite2D", "Chao", texture=f'ExtResource("{tex("rodape")}")', centered="false", flip_v="true",
           position=v2(x + w * 0.08, BEIRA_Y - 8 + h * fy), scale=v2(w * 0.84 / 8, 7 / 64), modulate="Color(1, 1, 1, 0.75)")
for i, (p, x, y, e) in enumerate([("poca-1", 980, 860, 0.3), ("poca-2", 1420, 1500, 0.3), ("poca-3", 640, 1460, 0.28),
                                   ("poca-4", 1900, 1950, 0.3), ("folhas", 300, 1700, 0.2), ("pedras", 1100, 1900, 0.22),
                                   ("cogumelos", 2250, 1400, 0.2), ("tabua", 1500, 1300, 0.2)]):
    decalque(f"D{i}_{p}", p, x, y, e)
POCAS = [(980, 860, 60), (1420, 1500, 60), (640, 1460, 55), (1900, 1950, 60)]
# manchas grandes e escuras por cima do chão: a repetição do calçamento some
no("Sujeira", "Polygon2D", "Chao", texture=f'ExtResource("{tex("sujeira")}")', texture_repeat="2",
   texture_scale=v2(512 / 760, 512 / 760), polygon=f"PackedVector2Array(0, {RUA_BASE - 40}, {W}, {RUA_BASE - 40}, {W}, {H}, 0, {H})")
# profundidade: o norte (mais longe) fica mais escuro e azulado; a beira de baixo, perto da câmera, um pouco também
_g = [(RUA_BASE - 40, 0.42), (RUA_BASE + 260, 0.12), (1500, 0.0), (H, 0.08)]
for i in range(len(_g) - 1):
    (y0, a0), (y1, a1) = _g[i], _g[i + 1]
    no(f"Profundidade{i}", "Polygon2D", "Chao", polygon=f"PackedVector2Array(0, {y0}, {W}, {y0}, {W}, {y1}, 0, {y1})",
       vertex_colors=f"PackedColorArray(0.04, 0.05, 0.12, {a0}, 0.04, 0.05, 0.12, {a0}, 0.04, 0.05, 0.12, {a1}, 0.04, 0.05, 0.12, {a1})")

# ---------- água e margens (colisão) ----------
x = 0
for px in PONTES + [W]:
    agua.append((x, AGUA_Y0 - 70, px - x, AGUA_Y1 - AGUA_Y0 + 75))
    x = px + tamanho("ponte", ESC_PONTE)[0]

# ---------- capítulo da Dona Espiral (desenha por cima do chão, por baixo do que fica em pé) ----------
REFLEXO = (1105, AGUA_Y0 - 70, 100, AGUA_Y1 - AGUA_Y0 + 75)     # ponte de reflexo: só existe sob o facho
LEITORA = (620, 1590)
PEGADAS = [(700, 718), (790, 790), (930, 870), (1080, 940), (1155, 985), (1155, 1240),
           (1080, 1320), (900, 1430), (720, 1520), LEITORA]
no("Capitulo", "Node2D", ".", script=f'ExtResource("{recurso("Script", "res://scripts/capitulo.gd")}")',
   metadata__reflexo="Rect2(%d, %d, %d, %d)" % REFLEXO, metadata__leitora=v2(*LEITORA),
   metadata__pegadas="PackedVector2Array(" + ", ".join(f"{x}, {y}" for x, y in PEGADAS) + ")",
   metadata__janela="Rect2(PLACEHOLDER_JANELA)")

# ---------- coisas em pé ----------
no("Contato", "Node2D", ".")       # preenchido no fim, quando todas as coisas em pé já estão no lugar
no("Mundo", "Node2D", ".", y_sort_enabled="true")
fachadas = []
E = 0.34
# portas medidas contra a Lume (140 px na captura): botica 1,7H, azul 1,1H, pedra 1,17H, enxaimel 1,03H
LUAR_FACHADA = "1.25, 1.32, 1.5"
ESCALA_CASA = {"casa-azul": E * 1.3, "casa-pedra": E * 1.2, "casa-enxaimel": E * 1.36}
# teste: casa azul desenhada a ~33° (sugestão do Gemini). False volta a peça antiga.
CASA_TESTE = "casa-azul-teste" in M
if CASA_TESTE:
    # 10% maior que a casa azul antiga: a porta chega a ~1,45 vez a altura da Lume (rodada 3)
    ESCALA_CASA["casa-azul-teste"] = 689 * E * 1.3 * 1.1 / M["casa-azul-teste"]["w"]
paredes_casa = []


def margem_base(peca):
    """Linhas vazias embaixo da calçada desenhada (em pixels da peça): descontadas, todas as calçadas
    pousam na mesma linha da rua (rodada 4: a enxaimel ficava ~5 px acima das outras)."""
    from PIL import Image
    import numpy as np
    a = np.asarray(Image.open(RAIZ / f"assets/pecas/{peca}.png"))[..., 3]
    linhas = np.where((a > 128).sum(1) > a.shape[1] * 0.3)[0]
    return a.shape[0] - 1 - int(linhas[-1])


x = 30
for nome, peca, gap, flip in [("CasaPedra", "casa-pedra", 25, False), ("Biblioteca", "biblioteca", 20, False),
                              ("CasaAzul", "casa-azul-teste" if CASA_TESTE else "casa-azul", 30, False), ("Botica", "botica", 25, False),
                              ("CasaEnxaimel", "casa-enxaimel", 20, False), ("CasaPedra2", "casa-pedra", 0, True)]:
    # tom frio e um pouco mais claro: de noite as massas dos prédios não somem no preto (luz direcional
    # não serve: no renderer Compatibility ela ignora a máscara e clareia o chão junto)
    w, h_casa = em_pe(nome, peca, x, RUA_BASE, ESCALA_CASA.get(peca, E), flip=flip, modulate=f"Color({LUAR_FACHADA}, 1)",
                      offset=v2(0, -M[peca]["h"] + margem_base(peca)))
    fachadas.append((x, w))
    paredes_casa.append((x, w, peca, flip))
    if nome == "Biblioteca":
        BIB_X, BIB_W = x, w
        # lanterna de parede ao lado da porta: apagada (a biblioteca está no escuro); o capítulo acende
        # só se a Lume gastar a Brasa no fim
        LANTERNA_BIB = (x + w * 0.8, RUA_BASE - h_casa * 0.22)
        # vidros da janela de sacada (medidos na peça: 21%-50% da largura, 71%-85% da altura)
        _, bh = tamanho(peca, E)
        JANELA = f"{x + w * 0.21:.0f}, {RUA_BASE - bh + bh * 0.71:.0f}, {w * 0.29:.0f}, {bh * 0.14:.0f}"
    if nome == "Botica":
        BOT_X, BOT_W = x, w
    x += w + gap
paredes.append((0, 0, W, RUA_BASE + 4))      # a Lume (raio 11) fica sempre na frente das fachadas

ESC_FONTE = 0.22
# a ordenação por y usa o centro da bacia (26% da altura acima da base), não a borda da frente:
# quem está do lado, na metade da frente, aparece na frente da fonte
SUBIR_FONTE = tamanho("fonte", ESC_FONTE)[1] * 0.26
wf, hf = em_pe("Fonte", "fonte", 1200 - tamanho("fonte", ESC_FONTE)[0] / 2, 1650, ESC_FONTE,
               colisao=(0.06, 0.94, 150), sombra=(0.08, 0.92, 130),
               position=v2(1200 - tamanho("fonte", ESC_FONTE)[0] / 2, 1650 - SUBIR_FONTE),
               offset=v2(0, -M["fonte"]["h"] + SUBIR_FONTE / ESC_FONTE))
FONTE_X = 1200
luzes.append((FONTE_X, 1650 - hf * 0.86, 240, 0.95))   # o lampião no topo da fonte
E_BARRIL, E_CAIXOTES = 314 * 0.175 / M["barril"]["w"], 358 * 0.2 / M["caixotes"]["w"]   # mesma largura dos antigos
wt, ht = em_pe("Torre", "torre", 2040, 1930, 735 * E / M["torre"]["w"], colisao=(0.04, 0.96, 70), sombra=(0.05, 0.95, 60))
for i, (x, base, aceso) in enumerate([(780, 1560, True), (1580, 1900, True), (340, 1940, False), (1950, 900, True), (150, 900, False)]):
    peca = "poste-aceso" if aceso else "poste-apagado"
    w, h = em_pe(f"Poste{i}", peca, x, base, 0.16, colisao=(0.3, 0.7, 14), sombra=(0.35, 0.65, 12))
    if aceso:
        luzes.append((x + w / 2, base - h * 0.9, 170, 0.85))
for nome, peca, x, base, e, flip in [("Barril", "barril", 1660, 745, E_BARRIL, False), ("Caixotes", "caixotes", 1730, 760, E_CAIXOTES, False),
                                     ("Carrinho", "carrinho", 230, 790, 0.2, False), ("Vasos", "vasos", BIB_X + BIB_W - 30, 735, 0.18, False),
                                     ("Banco", "banco", 860, 1780, 0.22, False), ("Banco2", "banco", 1430, 1790, 0.22, True),
                                     ("Barril2", "barril", 2270, 1990, E_BARRIL, False), ("Caixotes2", "caixotes", 60, 1500, E_CAIXOTES, True)]:
    em_pe(nome, peca, x, base, e, flip=flip, colisao=(0.08, 0.92, 22), sombra=(0.1, 0.9, 20))
for i, (p, x, base) in enumerate([("mato-1", 380, 1320), ("mato-2", 2000, 1290), ("mato-3", 560, 1990), ("mato-4", 2330, 1560),
                                   ("mato-2", 1330, 850), ("mato-1", 860, 1250), ("mato-3", 2120, 760), ("mato-4", 20, 1240)]):
    em_pe(f"Mato{i}", p, x, base, 0.18, contato=False)

# capítulo 2: barracas com toldo, abrigos da chama quente no caminho da fonte até a botica
E_BARRACA = 138 / M["barraca"]["h"]
ABRIGOS = []
for i, (cx, base) in enumerate([(1628, 1345), (1625, 905)]):   # cabeceiras da ponte da direita
    wb, _ = em_pe(f"Barraca{i}", "barraca", cx - tamanho("barraca", E_BARRACA)[0] / 2, base, E_BARRACA,
                  colisao=(0.12, 0.88, 18), sombra=(0.1, 0.9, 22))
    ABRIGOS.append((cx, base - 8))

MORADORAS = [("espiral", BIB_X + BIB_W * 0.62, RUA_BASE + 12, "Dona Espiral"),
             ("bergamota", BOT_X + BOT_W * 0.8, RUA_BASE + 14, "Bergamota"),
             ("tique", 2040 + wt / 2 + 70, 1955, "Tique")]
ALTURA_MORADORA = {"espiral": 100, "bergamota": 98, "tique": 96}
for nome, x, y, rotulo in MORADORAS:
    e = ALTURA_MORADORA[nome] / M[nome]["h"]
    no(nome, "Sprite2D", "Mundo", light_mask="2", position=v2(x, y), scale=v2(e, e),
       texture=f'ExtResource("{tex(nome)}")', offset=v2(0, -M[nome]["h"] / 2), metadata__nome=f'"{rotulo}"')
    # sombra no chão bem marcada (de noite uma mancha fraca some) e um pé que segura a luz, como os caixotes
    contatos.append((x, y + 3, 92.0, 28.0, "1.0"))
    sombras.append(elipse(x, y - 5, 16, 6))
for i, (x, y) in enumerate([(560, 790), (1020, 1880)]):
    instancia(f"Gancho{i}", "Mundo", cena_gancho, position=v2(x, y))
for i, (x, y) in enumerate([(320, 820), (2150, 820), (700, 1700), (1700, 1450), (2250, 1850), (BIB_X + BIB_W * 0.4, RUA_BASE + 40)]):
    extra = dict(tipo='"miuda"', frag=str(i))   # cada miúda guarda um fragmento da lembrança
    if i == 5:  # a sombra grudenta na porta da biblioteca
        extra = dict(textura=f'ExtResource("{tex("sombra-grudenta")}")', altura="70.0", tipo='"grudenta"')
    instancia(f"Sombra{i}", "Mundo", cena_sombra, position=v2(x, y), **extra)
instancia("Lume", "Mundo", cena_lume, position=v2(1200, 1840))

# sombras de contato: onde cada coisa encosta no chão (as fachadas ganham uma faixa larga e escura)
for i, (cx, base, w, alto, *forca) in enumerate(contatos):
    fachada = base == RUA_BASE
    sx = w * (1.08 if fachada else 1.0) / 512
    sy = (60.0 if fachada else alto) / 160
    no(f"S{i}", "Sprite2D", "Contato", texture=f'ExtResource("{tex("sombra-contato")}")', position=v2(cx, base - (8 if fachada else 2)),
       scale=v2(sx, sy), modulate="Color(1, 1, 1, %s)" % (forca[0] if forca else "0.8" if fachada else "0.75"))

# becos: a parede de cada casa faz sombra no chão do beco ao lado (dá recuo ao vão)
_LAT = 16


def borda_parede(peca):
    """Onde a parede de verdade começa e termina (fração da largura), medido a 70% da altura da peça:
    a calçada desenhada é mais larga que a casa, e a sombra presa na borda da imagem flutuava no beco."""
    from PIL import Image
    import numpy as np
    a = np.asarray(Image.open(RAIZ / f"assets/pecas/{peca}.png"))[..., 3]
    xs = np.where(a[int(a.shape[0] * 0.7)] > 128)[0]
    return xs[0] / a.shape[1], (xs[-1] + 1) / a.shape[1]


for i, (fx, fw, peca, espelho) in enumerate(paredes_casa):
    e, d = borda_parede(peca)
    if espelho:
        e, d = 1 - d, 1 - e
    for lado, px, flip in (("D", fx + fw * d - 2, False), ("E", fx + fw * e - _LAT + 2, True)):
        no(f"Lateral{i}{lado}", "Sprite2D", "Contato", texture=f'ExtResource("{tex("parede-lateral")}")', centered="false",
           flip_h="true" if flip else "false", position=v2(px, RUA_BASE - 120), scale=v2(_LAT / 64, 117 / 64))

# meio-fio: linha escura e curta onde a calçada das casas encontra a rua (o resto da sombra larga continua)
for i, (fx, fw) in enumerate(fachadas):
    no(f"Rodape{i}", "Sprite2D", "Contato", texture=f'ExtResource("{tex("rodape")}")', centered="false", flip_v="true",
       position=v2(fx + 2, RUA_BASE - 3), scale=v2((fw - 4) / 8, 16 / 64))

# ---------- física, sombras projetadas e marcadores ----------
paredes += [(-50, -50, W + 100, 50), (-50, H, W + 100, 50), (-50, 0, 50, H), (W, 0, 50, H)]
for corpo, camada, lista in [("Paredes", "1", paredes), ("AguaFunda", "2", agua)]:
    no(corpo, "StaticBody2D", ".", collision_layer=camada, collision_mask="0")
    for i, (x, y, w, h) in enumerate(lista):
        s = sub_rec("RectangleShape2D", f"size = {v2(w, h)}")
        no(f"C{i}", "CollisionShape2D", corpo, position=v2(x + w / 2, y + h / 2), shape=f'SubResource("{s}")')
# borda do mundo: o chão some numa névoa de 100 px nas laterais e embaixo (no mapa geral não termina num corte seco)
BORDA, _bn = 180, "0.05, 0.055, 0.11"   # rodada 4: mais larga e mais fraca (de noite engolia a margem)
no("BordaNevoa", "Node2D", ".", z_index="20")
_y0 = RUA_BASE - 172
for nome, pts, cores in [
        ("E", (0, _y0, BORDA, _y0, BORDA, H, 0, H), (1, 0, 0, 1)),
        ("D", (W - BORDA, _y0, W, _y0, W, H, W - BORDA, H), (0, 1, 1, 0)),
        ("Baixo", (0, H - BORDA, W, H - BORDA, W, H, 0, H), (0, 0, 1, 1))]:
    no(nome, "Polygon2D", "BordaNevoa", polygon="PackedVector2Array(" + ", ".join(str(v) for v in pts) + ")",
       vertex_colors="PackedColorArray(" + ", ".join(f"{_bn}, {0.5 * a}" for a in cores) + ")")
no("SombrasProjetadas", "Node2D", ".")
for i, pts in enumerate(sombras):
    s = sub_rec("OccluderPolygon2D", "polygon = PackedVector2Array(" + ", ".join(f"{x:.1f}, {y:.1f}" for x, y in pts) + ")")
    no(f"O{i}", "LightOccluder2D", "SombrasProjetadas", occluder=f'SubResource("{s}")')
no("Pocas", "Node2D", ".")
for i, (x, y, r) in enumerate(POCAS):
    no(f"Poca{i}", "Marker2D", "Pocas", position=v2(x, y), metadata__raio=str(float(r)))
no("Fonte", "Marker2D", ".", position=v2(FONTE_X, 1650 - SUBIR_FONTE))   # centro da bacia: recarga em volta toda
no("LanternaBiblioteca", "Marker2D", ".", position=v2(*LANTERNA_BIB))
# capítulo 2: fogão da botica, calçada coberta pelos beirais, abrigos e as sombras das ervas
no("Fogao", "Marker2D", ".", position=v2(BOT_X + BOT_W * 0.56, RUA_BASE + 24))
no("Calcada", "Marker2D", ".", position=v2(0, RUA_BASE + 70))
for i, (x, y) in enumerate(ABRIGOS):
    no(f"Abrigo{i}", "Marker2D", ".", position=v2(x, y))
for i, (x, y) in enumerate([(2280, 1640), (130, 1440), (330, 1870)]):
    no(f"Erva{i}", "Marker2D", ".", position=v2(x, y))   # o capítulo acende no fim com a Brasa
no("LuzesFixas", "Node2D", ".", script=f'ExtResource("{script_luzes}")')
for i, (x, y, r, e) in enumerate(luzes):
    no(f"Luz{i}", "Marker2D", "LuzesFixas", position=v2(x, y), metadata__raio=str(float(r)), metadata__energia=str(e))
instancia("HUD", ".", cena_hud)

nos[:] = [n.replace("PLACEHOLDER_JANELA", JANELA) for n in nos]
texto = (f"[gd_scene load_steps={len(ext) + len(sub) + 1} format=3]\n\n" + "\n".join(ext) + "\n\n"
         + "\n\n".join(sub) + "\n\n" + "\n\n".join(nos) + "\n")
(RAIZ / "scenes/praca.tscn").write_text(texto, encoding="utf-8")
print("ok", len(nos), "nós", len(paredes), "paredes", len(sombras), "sombras")
