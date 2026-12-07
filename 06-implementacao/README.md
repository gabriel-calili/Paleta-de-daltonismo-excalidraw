# 7 — Implementação experimental: filtro de deuteranopia e paleta acessível

> **Em palavras simples:** implementamos na prática um filtro visual (*display-only*) para daltonismo/deuteranopia no Excalidraw, cobrindo traços, preenchimentos, notas adesivas, cores customizadas, imagens raster/SVG e o seletor de cores (`ColorPicker`), acionável via **Preferências → Paleta para daltonismo**, Command Palette ou atalho **`Alt + C`**. Todo o comportamento é verificado por tipagem (`tsc`) e **121 verificações** automatizadas no Vitest.

## O que foi implementado (por camada)

| Arquivo alterado | Papel na intervenção | Evidência / Testes |
|---|---|---|
| `packages/common/src/colors.ts` | Helpers WCAG (`getContrastRatio`, `meetsContrast`), `ACCESSIBLE_COLOR_PALETTE` (Okabe & Ito), `ACCESSIBLE_COLOR_MAP` (10 famílias cromáticas + preto + nota adesiva), `applyAccessiblePaletteFilter`, `applyColorFilters`, `daltonizeDeuteranopiaRgb`, `daltonizeDeuteranopiaImageData`. | `packages/common/src/colors.test.ts` (**103** testes `[M]`) |
| `packages/element/src/shape.ts` | Cache `ShapeCache` com chave `(theme, accessiblePalette)` e filtragem *display-only* em `_generateElementShape` (ignorada se `isExporting`). | `packages/element/tests/shape.test.ts` (**9** testes `[M]`) |
| `packages/element/src/renderElement.ts` | Uso de `applyColorFilters` em texto, freedraw e `stickynote`; daltonização de imagens via `tempCanvas` + `daltonizeDeuteranopiaImageData` com fallback CORS e suporte Safari; invalidação de `ExcalidrawElementWithCanvas`. | `packages/element/src/renderElement.ts:478-685` `[L]` |
| `packages/excalidraw/actions/actionToggleAccessiblePalette.tsx`, `shortcuts.ts` | Ação `accessiblePalette` com atalho **`Alt + C`** (não conflita com Brave/Chrome). | `packages/excalidraw/tests/colorTargets.test.ts` (**8** testes `[M]`) |
| `packages/excalidraw/appState.ts`, `types.ts`, `DefaultItems.tsx`, `CommandPalette.tsx`, `locales/` | Flag `accessiblePaletteEnabled` persistida apenas no navegador (`browser: true, export: false, server: false`), menu em Preferências e traduções `en`/`pt-BR`. | `packages/excalidraw/tests/shortcuts.test.tsx` (**1** teste `[M]`) |
| `packages/excalidraw/components/ColorPicker/*`, `wysiwyg/textWysiwyg.tsx`, `App.tsx` | Sincronização visual de swatches e editor de texto com `applyColorFilters`. | `[L]` `ColorPicker.tsx:293-297`, `App.tsx:2673,2700` |
| [`PR_DESCRIPTION.md`](PR_DESCRIPTION.md) | Texto pronto para o Pull Request no GitHub. | — |
| [`REVISAO.md`](REVISAO.md) | Roteiro para revisão pelo segundo integrante (`@gabriel-calili`) no PR. | Roteiro pronto para registro no PR |
| [`demo.ps1`](demo.ps1) · [`demo-saida.txt`](demo-saida.txt) | Script executável de verificação (`tsc --noEmit` + Vitest) e sua saída real gravada. | Executado em 06/12/2026 `[M]` |
| [`tests/`](tests/README.md) | Documentação dos testes da intervenção + [`patch-testes.diff`](tests/patch-testes.diff) (os arquivos executáveis ficam em `packages/`). | 121 verificações `[M]` |
| [`evidencias/`](evidencias/README.md) | Log dos commits (`commits-intervencao.txt`) e diff real do código (`diff-codigo.diff`). | `[L][GH]` |
| [`ci/`](ci/test.yml) | Cópias dos workflows do projeto (`.github/workflows/test.yml`, `lint.yml`, `test-coverage-pr.yml`). | `[L]` |

## Histórico de commits na branch

| Commit | Descrição |
|---|---|
| `b7b9d1fe` | `test(common): add WCAG contrast and accessible palette tests` |
| `bbd58a79` | `feat(common): add WCAG contrast helpers and colorblind-safe palette` |
| `8c5d2fad` | `feat(excalidraw): add colorblind-safe palette preference toggle` |
| `5aa44022` | `testes do filtro de paleta acessível` |
| `412f3b04` | `paleta para daltonismo vira filtro de visualização` |
| `34842412` | `feat(excalidraw): expand deuteranopia filter to fills, images, custom colors and add Alt+C shortcut` |

## Como executar e demonstrar ao professor

### 1. Verificação automatizada (linha de comando)
```powershell
powershell -ExecutionPolicy Bypass -File .\trabalho-excalidraw\06-implementacao\demo.ps1
```

### 2. Demonstração visual no navegador (antes/depois sob deuteranopia)
1. Suba o aplicativo com `yarn start`.
2. Crie formas com traços e preenchimentos vermelhos/verdes e cole uma imagem com tons vermelho-verde (ex.: placa de teste de Ishihara).
3. No Chrome/Edge/Brave, abra o DevTools (`F12`) → `Ctrl + Shift + P` → **Show Rendering** → **Emulate vision deficiencies: Deuteranopia**.
4. Pressione **`Alt + C`** para alternar o filtro:
   - **Desligado:** vermelho e verde colidem na simulação (o número da placa some/esmaece).
   - **Ligado:** a paleta Okabe-Ito e a daltonização deslocam o contraste para o eixo azul-amarelo, separando claramente traços, fundos e a imagem.
5. Ao exportar (PNG/SVG), confirme que as cores originais são mantidas intactas.

## Pull Request e CI
- **Workflow existente do projeto:** cópia em [`ci/test.yml`](ci/test.yml) (`.github/workflows/test.yml`).
- **Pull Request no fork:** branch `trabalho-pratico-finalizado` / `feat/seletor-paleta` → `master` em `https://github.com/GabrielFontesDev/excalidraw` (texto pronto em [`PR_DESCRIPTION.md`](PR_DESCRIPTION.md)).
- **Revisão do outro integrante:** roteiro e parecer em [`REVISAO.md`](REVISAO.md) (`@gabriel-calili`).
