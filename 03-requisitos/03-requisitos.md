# 4 — Requisitos reconstruídos do Excalidraw

> **Em palavras simples:** **requisito funcional** é o que o sistema faz para o usuário; **requisito não funcional** é como o sistema se comporta (desempenho, acessibilidade, privacidade, portabilidade). Cada item abaixo aponta para evidências reais no código ou configuração.
> As **histórias de usuário** seguem o formato *"Como [quem], quero [o quê], para [por quê]"* com cenários *Dado / Quando / Então*: **HU01** retrata comportamento existente do editor e **HU02–HU04** especificam a evolução proposta e implementada.

Convenção: `[L]` arquivo local (`arquivo:linha`), `[M]` medido/executado por nós.

## Requisitos funcionais (RF)

| ID | Requisito Funcional | Evidência |
|---|---|---|
| **RF01** | O sistema deve permitir **criar, editar e renderizar** formas geométricas, setas, textos, traços livres, notas adesivas, frames e imagens no canvas 2D em estilo *hand-drawn*. | `[L]` `packages/element/src/shape.ts:846` (`_generateElementShape`), `packages/element/src/renderElement.ts:464` (`drawElementOnCanvas`) |
| **RF02** | O sistema deve oferecer um **seletor de cores** (*ColorPicker*) com atalhos rápidos (*top picks*), paleta completa, tonalidades e cores personalizadas para traço, fundo e canvas. | `[L]` `packages/excalidraw/components/ColorPicker/ColorPicker.tsx:557`, `TopPicks.tsx`, `PickerColorList.tsx`, `ShadeList.tsx`, `CustomColorList.tsx` |
| **RF03** | O sistema deve permitir **alternar filtros visuais** (modo escuro e paleta acessível para daltonismo/deuteranopia) apenas na exibição, sem modificar os dados originais dos elementos. | `[L]` `packages/common/src/colors.ts:86` (`applyDarkModeFilter`), `:405` (`applyAccessiblePaletteFilter`), `:433` (`applyColorFilters`); `packages/excalidraw/actions/actionToggleAccessiblePalette.tsx` |
| **RF04** | O sistema deve **exportar cenas** para PNG, SVG e JSON preservando as cores reais armazenadas nos elementos (ignorando filtros visuais locais de acessibilidade). | `[L]` `packages/excalidraw/scene/export.ts:838` (`exportToCanvas`), `packages/element/src/shape.ts:864` (`!isExporting`), `packages/element/tests/shape.test.ts:123-135` |

## Requisitos não funcionais (RNF)

| ID | Categoria | Requisito Não Funcional | Evidência |
|---|---|---|---|
| **RNF01** | **Desempenho** | A geração de formas e bitmaps offscreen deve usar cache (`ShapeCache` e `ExcalidrawElementWithCanvas`), recalculando apenas quando zoom, tema, recorte ou `accessiblePalette` mudarem. | `[L]` `packages/element/src/shape.ts:88-184` (`ShapeCache` com `WeakMap`), `packages/element/src/renderElement.ts:210-221`, `:753-758` |
| **RNF02** | **Acessibilidade (WCAG)** | As cores de traço da paleta acessível devem atingir razão de contraste mínima **3:1** sobre fundo branco (WCAG 2.x SC 1.4.11) e permanecer distinguíveis sob deuteranopia. | `[L]` `packages/common/src/colors.ts:310-329`, `:624-670` (`WCAG_MIN_CONTRAST_GRAPHICS = 3`, `meetsContrast`); `[M]` `packages/common/src/colors.test.ts:424,492` |
| **RNF03** | **Privacidade e Segurança** | A colaboração em salas deve ser criptografada ponta a ponta, e preferências locais de acessibilidade (`accessiblePaletteEnabled`) devem ficar restritas ao navegador sem vazar em exportações ou servidor. | `[L]` `README.md:18`, `packages/excalidraw/appState.ts:238` (`accessiblePaletteEnabled: { browser: true, export: false, server: false }`) |
| **RNF04** | **Internacionalização e Portabilidade** | Rótulos da interface devem suportar múltiplos idiomas (`locales/`) e a manipulação de pixels em imagens deve ter tratamento seguro para Safari e CORS. | `[L]` `packages/excalidraw/locales/en.json:207`, `pt-BR.json:199`, `packages/element/src/renderElement.ts:586,655` (`isSafari` e `try/catch` em `getImageData`) |

---

## Histórias de usuário e cenários de teste

### HU01 — Desenho e troca de cores no editor (Persona 1) · *existente*
**Como** arquiteta de software, **quero** aplicar cores de traço e preenchimento em formas pelo seletor rápido, **para** destacar componentes diferentes durante uma reunião.

- **Cenário 1.1 — Aplicar cor da paleta**\
  **Dado que** um retângulo está selecionado no canvas,\
  **Quando** escolho vermelho (`#e03131`) no seletor de traço,\
  **Então** o elemento passa a armazenar `strokeColor: "#e03131"` e o canvas o desenha nessa cor.
- **Cenário 1.2 — Exportar mantendo a cor original**\
  **Dado que** a cena contém elementos coloridos no editor,\
  **Quando** exporto a cena (`isExporting: true`),\
  **Então** as cores originais dos elementos são preservadas no arquivo exportado (`packages/element/tests/shape.test.ts:123-135`).

### HU02 — Ativar filtro de deuteranopia por atalho ou menu (Persona 2) · *evolução*
**Como** usuário com deuteranopia, **quero** ligar e desligar a paleta acessível pelo menu Preferências ou pelo atalho `Alt + C`, **para** enxergar diferenças entre cores sem alterar o desenho original.

- **Cenário 2.1 — Ativação via atalho `Alt + C`**\
  **Dado que** `appState.accessiblePaletteEnabled` é `false`,\
  **Quando** o usuário pressiona `Alt + C`,\
  **Então** `actionToggleAccessiblePalette` alterna `accessiblePaletteEnabled` para `true` e re-renderiza canvas e `ColorPicker`.
- **Cenário 2.2 — Desativação restaura cores originais**\
  **Dado que** há um retângulo com `strokeColor: "#e03131"` e o filtro está ligado (exibindo `#d55e00`),\
  **Quando** o usuário desativa o filtro,\
  **Então** o canvas volta a desenhar `#e03131` e `rect.strokeColor` permanece `#e03131` `[M]` (`packages/element/tests/shape.test.ts:110-121`).

### HU03 — Adaptação de traços, preenchimentos e cores customizadas (Persona 2) · *evolução*
**Como** estudante com deuteranopia, **quero** que traços, preenchimentos da paleta e cores personalizadas sejam adaptados pelo filtro, **para** diferenciar vermelho e verde em qualquer diagrama.

- **Cenário 3.1 — Mapeamento da paleta padrão**\
  **Dado que** um elemento usa traço `#e03131` e preenchimento `#2f9e44` (ou fundo `#b2f2bb`),\
  **Quando** `applyAccessiblePaletteFilter` executa com o filtro ativo,\
  **Então** `#e03131` é mapeado para `#d55e00`, `#2f9e44` para `#009e73` e `#b2f2bb` para um tom verde-azulado claro `[M]` (`colors.test.ts:440-468`).
- **Cenário 3.2 — Daltonização de cor customizada com alpha**\
  **Dado que** uma forma usa uma cor fora da paleta como `#ff000080` ou `#123456`,\
  **Quando** o filtro está ativo,\
  **Então** `daltonizeDeuteranopiaRgb` adapta a cor preservando o sufixo alpha `80`, enquanto `"transparent"` e acromáticos (`#ffffff`, `#808080`) ficam inalterados `[M]` (`colors.test.ts:470-484`).

### HU04 — Daltonização de imagens inseridas no canvas (Persona 2) · *evolução*
**Como** usuário com deuteranopia, **quero** que imagens inseridas no Excalidraw (como gráficos ou testes de Ishihara) também sejam filtradas, **para** conseguir distinguir regiões vermelhas e verdes nas figuras.

- **Cenário 4.1 — Processamento de pixels com o filtro ativo**\
  **Dado que** há uma imagem no canvas e `accessiblePalette` está ligado (`isExporting: false`),\
  **Quando** `drawElementOnCanvas` renderiza a imagem,\
  **Então** `daltonizeDeuteranopiaImageData` desloca a diferença verde-vermelho para o canal azul mantendo o canal alpha (`colors.test.ts:519-536`).
- **Cenário 4.2 — Fallback seguro para imagem cross-origin**\
  **Dado que** uma imagem externa bloqueia `getImageData` (canvas *tainted*),\
  **Quando** ocorre exceção na leitura dos pixels,\
  **Então** o bloco `try/catch` captura o erro e desenha a imagem normalmente sem travar o editor (`renderElement.ts:655-668`).
