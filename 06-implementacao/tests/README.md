# Testes Automatizados da Intervenção

> Os testes executáveis estão no repositório de código-fonte do fork (`packages/*/`), garantindo que a suíte oficial do Excalidraw execute integralmente. O arquivo [`patch-testes.diff`](patch-testes.diff) guarda o diff completo das adições feitas nos testes.

## Arquivos de teste cobertos

| Arquivo no repositório de código (fork) | O que testa | Quantidade |
|---|---|---|
| [`packages/common/src/colors.test.ts`](https://github.com/GabrielFontesDev/excalidraw/blob/trabalho-pratico-finalizado/packages/common/src/colors.test.ts) | `getContrastRatio`, `meetsContrast`, `ACCESSIBLE_COLOR_PALETTE`, `applyAccessiblePaletteFilter` (paleta, fundos, cores customizadas e alpha), `applyColorFilters`, `daltonizeDeuteranopiaRgb` e `daltonizeDeuteranopiaImageData`. | **103** |
| [`packages/element/tests/shape.test.ts`](https://github.com/GabrielFontesDev/excalidraw/blob/trabalho-pratico-finalizado/packages/element/tests/shape.test.ts) | Filtro *display-only* em `ShapeCache.generateElementShape` (não altera o elemento salvo, invalida cache ao desligar, nunca aplica quando `isExporting: true`). | **9** |
| [`packages/excalidraw/tests/colorTargets.test.ts`](https://github.com/GabrielFontesDev/excalidraw/blob/trabalho-pratico-finalizado/packages/excalidraw/tests/colorTargets.test.ts) | `actionToggleAccessiblePalette`, estado inicial `accessiblePaletteEnabled: false` e alternância em `AppState`. | **8** |
| [`packages/excalidraw/tests/shortcuts.test.tsx`](https://github.com/GabrielFontesDev/excalidraw/blob/trabalho-pratico-finalizado/packages/excalidraw/tests/shortcuts.test.tsx) | Registro geral de atalhos do editor. | **1** |

## Como executar
No repositório do código-fonte (`GabrielFontesDev/excalidraw`, branch `trabalho-pratico-finalizado`):
```powershell
powershell -ExecutionPolicy Bypass -File .\trabalho-excalidraw\06-implementacao\demo.ps1
```
Resultado verificado em [`../demo-saida.txt`](../demo-saida.txt): **4 arquivos de teste, 121/121 testes passaram**.
