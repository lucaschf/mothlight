# Mothlight

Jogo 2D fofo e sombrio. Lume, uma menina-mariposa com um lampião, atravessa à noite uma cidade alagada e acolhe as sombras que guardam as lembranças dos moradores. O nome de trabalho era *Lampião*.

- **Página do jogo:** https://lucaschf.github.io/mothlight/
- **Jogar no navegador:** https://lucaschf.github.io/mothlight/jogar/
- **Windows, Linux e Android:** [Releases](https://github.com/lucaschf/mothlight/releases) (instalador e portátil para Windows, AppImage e .deb, APK)

## Estrutura

| Pasta | O que tem |
|---|---|
| `godot/` | O jogo (Godot 4.8, renderizador Compatibility). Detalhes em [`godot/LEIA-ME.md`](godot/LEIA-ME.md) |
| `art/` | Bíblia de arte, originais do Gemini (`art/assets/orig/`), scripts que recortam e geram as peças, críticas de arte |
| `docs/` | Página do jogo (GitHub Pages) e a versão web exportada em `docs/jogar/` |
| `prototipos/` | Os primeiros protótipos em HTML |

## Rodar e exportar

Abra `godot/project.godot` no Godot 4.8 e aperte F5. Para atualizar a versão web e os executáveis (os modelos de exportação do 4.8 precisam estar instalados):

```bash
cd godot
godot --headless --export-release "Web"       # vai para docs/jogar/
godot --headless --export-release "Windows"   # build/windows/Mothlight.exe
godot --headless --export-release "Linux"     # build/linux/Mothlight.x86_64
```

A versão web é exportada sem threads, porque o GitHub Pages não manda os cabeçalhos COOP/COEP.

## Versões

Cada tag `v*` roda `.github/workflows/release.yml`, que exporta com o Godot 4.8 e publica na release: `Mothlight-Setup.exe` (Inno Setup), `Mothlight-Portatil.exe`, `Mothlight-linux-x86_64.AppImage`, `Mothlight-linux-amd64.deb` e `Mothlight.apk`. As novidades vêm do `CHANGELOG.md`. Sem os segredos `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_ALIAS` e `ANDROID_KEYSTORE_PASSWORD`, o APK sai assinado com uma chave de depuração.

## Controles

- WASD ou setas: andar. Shift: asas. Segure o mouse ou Q: mirar o facho. E: interagir, pendurar o lampião e conversar. R: recomeçar. Esc: menu. F11: tela cheia.
- Toque (celular e tablet): joystick à esquerda, segure à direita para mirar o facho, botões E, asas e menu.
- Controle: analógico anda, RT ou RB facho, B ou LB asas, A ou X interage, Start menu.
