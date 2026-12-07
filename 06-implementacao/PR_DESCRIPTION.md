# feat(excalidraw): add non-destructive deuteranopia filter, image daltonization and Alt+C shortcut

<!-- Texto sugerido para abrir o Pull Request no fork GabrielFontesDev/excalidraw (branch trabalho-pratico-finalizado -> master). -->

## Resumo
Esta alteração adiciona um filtro visual não destrutivo (*display-only*) para acessibilidade de usuários com daltonismo (foco em deuteranopia), sem alterar os dados salvos nos elementos, exportações ou sessões colaborativas.

## O que foi feito
- **`@excalidraw/common` (`colors.ts`)**:
  - Helpers de contraste WCAG (`getContrastRatio`, `meetsContrast`, `WCAG_MIN_CONTRAST_GRAPHICS = 3`).
  - Paleta segura baseada em Okabe & Ito (`ACCESSIBLE_COLOR_PALETTE`) e mapeamento `ACCESSIBLE_COLOR_MAP` para traços, preenchimentos, todas as tonalidades da `COLOR_PALETTE` e nota adesiva padrão.
  - Daltonização RGB para deuteranopia (`daltonizeDeuteranopiaRgb` / `daltonizeDeuteranopiaImageData`) aplicada a cores personalizadas e imagens.
- **`@excalidraw/element` (`shape.ts`, `renderElement.ts`)**:
  - Integração do filtro no `ShapeCache` e `ExcalidrawElementWithCanvas` apenas quando `!isExporting`.
  - Suporte em formas, textos, notas adesivas e imagens (com fallback seguro para cross-origin/CORS e Safari).
- **`@excalidraw/excalidraw`**:
  - Preferência local `accessiblePaletteEnabled` (`browser: true, export: false, server: false`).
  - Toggle em *Preferências → Paleta para daltonismo*, Command Palette e atalho **`Alt + C`**.
  - Sincronização visual dos swatches no `ColorPicker`.

## Evidências de testes
- `node ./node_modules/typescript/bin/tsc --noEmit` → `exit code 0`
- `node ./node_modules/vitest/vitest.mjs run packages/common/src/colors.test.ts packages/element/tests/shape.test.ts packages/excalidraw/tests/colorTargets.test.ts packages/excalidraw/tests/shortcuts.test.tsx` → **4 arquivos de teste, 121/121 testes passaram**.
