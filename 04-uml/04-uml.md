# 5 — UML e compreensão do sistema

## Em palavras simples

**UML** é uma linguagem padronizada para **desenhar a estrutura e o comportamento de um software** antes de alterá-lo. Produzimos os 5 diagramas solicitados, cada um respondendo a uma pergunta diferente:

| Diagrama | Pergunta que ele responde |
|---|---|
| 5.1 Contexto | Quem usa o Excalidraw e com quais sistemas externos ele conversa? |
| 5.2 Classes | Quais são as principais classes, interfaces e tipos que controlam estado, formas e filtros de cor? |
| 5.3 Pacotes | Como o monorepo (`packages/` e `excalidraw-app/`) está organizado e quem depende de quem? |
| 5.4 Atividades | O que acontece passo a passo quando um elemento (shape, nota ou imagem) é renderizado no canvas? |
| 5.5 Sequência | Em que ordem as chamadas acontecem quando o usuário pressiona `Alt + C`? |

**Mini-glossário**
- **`AppState`:** objeto com o estado da sessão do editor (zoom, tema, `accessiblePaletteEnabled`).
- **`ShapeCache`:** cache em memória (`WeakMap`) que guarda as formas RoughJS geradas para evitar recalcular geometrias a cada quadro.
- **Filtro *display-only*:** filtro aplicado somente na hora de desenhar na tela (`renderElement` / `ShapeCache` / `ColorPicker`), mantendo o elemento original intacto.
- **Daltonização:** transformação matemática de pixels RGB que desloca o sinal vermelho-verde perdido na deuteranopia para o eixo azul-amarelo.

Cada diagrama abaixo começa com uma explicação em palavras simples, seguida de como lê-lo, e termina ligado ao código real na tabela de correspondências.

---

## 5.1 Diagrama de contexto

Mostra o Excalidraw como caixa-preta, seus usuários e os sistemas externos com os quais interage.

**Em palavras simples:** no centro está o **Excalidraw** rodando no navegador. À esquerda ficam os usuários (quem desenha, quem possui deuteranopia, colaboradores remotos e desenvolvedores que embutem a biblioteca). À direita ficam os serviços que dão suporte: o armazenamento local do navegador (onde fica salva a preferência do filtro) e o servidor de colaboração ponta a ponta.

**Como ler:** cada seta indica quem interage com quem e qual dado trafega.

```mermaid
flowchart LR
    user(["Usuário / Pessoa com Deuteranopia"])
    collabUser(["Colaborador Remoto"])
    dev(["Desenvolvedor Integrador (npm)"])

    subgraph SYS["Excalidraw (Navegador)"]
        webapp["excalidraw-app"]
        lib["@excalidraw/excalidraw"]
    end

    storage["Browser Storage<br/>(IndexedDB · localStorage)"]
    collabSrv["Servidor de Colaboração<br/>(Socket.IO · Firebase)"]
    gh["GitHub<br/>Issues · PRs · Actions (CI)"]

    user -->|"Desenha, exporta, alterna filtro (Alt+C)"| webapp
    webapp -->|"Renderiza canvas, UI e ações"| lib
    dev -->|"Embarca componente editor"| lib
    webapp -->|"Salva cena local e accessiblePaletteEnabled"| storage
    webapp <-->|"Sincroniza cena criptografada E2E"| collabSrv
    collabUser <-->|"Participa da sala compartilhada"| collabSrv
    gh -.->|"CI: vitest · tsc · eslint · size-limit"| SYS
```

---

## 5.2 Diagrama de classes

Recorte das **estruturas e classes centrais** ligadas ao ciclo de renderização, gerenciamento de ações e filtro de acessibilidade.

**Em palavras simples:** mostra as peças principais do editor:
1. **`App`** guarda o **`AppState`** (onde fica `accessiblePaletteEnabled`) e delega atalhos/menus ao **`ActionManager`**.
2. **`actionToggleAccessiblePalette`** responde ao atalho `Alt + C` ou clique em Preferências e inverte `accessiblePaletteEnabled`.
3. **`ShapeCache`** e **`ExcalidrawElementWithCanvas`** usam `(theme, accessiblePalette)` como chave de cache para redesenhar apenas quando o filtro muda.
4. **`ColorFilters`** (`colors.ts`) concentra o mapeamento Okabe & Ito (`ACCESSIBLE_COLOR_MAP`) e a daltonização (`daltonizeDeuteranopiaImageData`).

**Como ler as setas:**
- linha com seta sólida (`-->`): usa, referencia ou atualiza.
- seta tracejada (`..>`): depende de funções puras do módulo utilitário.

```mermaid
classDiagram
    direction LR

    class App {
        +state: AppState
        +actionManager: ActionManager
        +render()
    }

    class AppState {
        <<interface>>
        +theme: Theme
        +accessiblePaletteEnabled: boolean
        +viewBackgroundColor: string
        +currentItemStrokeColor: string
    }

    class ActionManager {
        +executeAction(action)
        +handleKeyDown(event)
    }

    class actionToggleAccessiblePalette {
        <<Action>>
        +name = "accessiblePalette"
        +perform(elements, appState)
        +keyTest(event)
        +checked(appState)
    }

    class ShapeCache {
        <<static class>>
        -cache: WeakMap
        +get(element, theme, accessiblePalette)
        +generateElementShape(element, renderConfig)
    }

    class ExcalidrawElementWithCanvas {
        <<interface>>
        +element: ExcalidrawElement
        +canvas: HTMLCanvasElement
        +theme: Theme
        +accessiblePalette: boolean
        +scale: number
    }

    class ColorFilters {
        <<module colors.ts>>
        +ACCESSIBLE_COLOR_PALETTE
        +ACCESSIBLE_COLOR_MAP
        +applyAccessiblePaletteFilter(color, enable)
        +applyDarkModeFilter(color, enable)
        +applyColorFilters(color, opts)
        +daltonizeDeuteranopiaRgb(r, g, b)
        +daltonizeDeuteranopiaImageData(data)
    }

    class ExcalidrawElement {
        <<interface>>
        +id: string
        +type: string
        +strokeColor: string
        +backgroundColor: string
    }

    class ColorPicker {
        <<React memo>>
        +color: string
        +theme: Theme
        +accessiblePalette: boolean
    }

    App --> AppState
    App --> ActionManager
    App --> ColorPicker
    ActionManager --> actionToggleAccessiblePalette
    actionToggleAccessiblePalette --> AppState : "alterna flag local"
    ExcalidrawElementWithCanvas --> ExcalidrawElement
    ShapeCache ..> ColorFilters : "applyAccessiblePaletteFilter"
    ExcalidrawElementWithCanvas ..> ColorFilters : "applyColorFilters / daltonizeDeuteranopiaImageData"
    ColorPicker ..> ColorFilters : "applyColorFilters"
```

---

## 5.3 Diagrama de pacotes

Organização do **monorepo** (`workspaces` no `package.json`) e dependências entre pacotes.

**Em palavras simples:** o Excalidraw não é um blocão único. A base matemática (`math`) e as regras de cor (`common`) ficam embaixo; acima delas fica o motor de desenho (`element`); acima dele fica o editor React (`excalidraw`); e no topo fica o site web (`excalidraw-app`).

**Como ler:** cada bloco é um pacote do workspace; a seta aponta para o pacote importado.

```mermaid
flowchart TB
    subgraph APP["«workspace» Aplicação Web"]
        webapp["excalidraw-app<br/>PWA · Collab · Firebase · IndexedDB"]
    end

    subgraph PKGS["«workspaces» packages/"]
        excal["@excalidraw/excalidraw<br/>App · UI · Actions · ColorPicker · Export"]
        elem["@excalidraw/element<br/>ShapeCache · renderElement · cropElement"]
        common["@excalidraw/common<br/>colors.ts · filtros · constantes · chaves"]
        math["@excalidraw/math<br/>geometria · clamp · radianos"]
        utils["@excalidraw/utils<br/>helpers públicos de exportação"]
        laser["@excalidraw/laser-pointer"]
        frac["@excalidraw/fractional-indexing"]
    end

    webapp --> excal
    webapp --> elem
    webapp --> common
    excal --> elem
    excal --> common
    excal --> math
    excal --> laser
    excal --> frac
    elem --> common
    elem --> math
    common --> math
    utils --> excal
```

---

## 5.4 Diagrama de atividades — renderização de elemento com filtro

Fluxo executado por `ShapeCache` e `drawElementOnCanvas` ao desenhar qualquer elemento no canvas.

**Em palavras simples:** antes de desenhar, o sistema pergunta duas coisas: *"Estou exportando o arquivo?"* e *"O filtro de daltonismo está ligado?"*. Se estiver exportando ou desligado, usa as cores originais. Se estiver ligado, imagens passam por daltonização pixel a pixel e vetores/textos/notas usam o mapeamento acessível; só depois aplica o modo escuro (se ativo).

**Como ler:** retângulos são ações, losangos são decisões (`Sim` / `Não`).

```mermaid
flowchart TD
    start(["Início da renderização do elemento"]) --> exp{"isExporting == true?"}
    exp -->|"Sim"| orig["Mantém strokeColor / backgroundColor / imagem originais"]
    exp -->|"Não"| filt{"accessiblePalette == true?"}
    filt -->|"Não"| orig
    filt -->|"Sim"| img{"Elemento é imagem?"}
    img -->|"Não (shape, texto, nota)"| vec["ShapeCache / renderElement aplica<br/>applyAccessiblePaletteFilter (Okabe-Ito ou RGB)"]
    img -->|"Sim (PNG/JPG/SVG)"| pix["Desenha em tempCanvas e aplica<br/>daltonizeDeuteranopiaImageData (com fallback try/catch)"]
    orig --> dark{"theme == DARK?"}
    vec --> dark
    pix --> dark
    dark -->|"Sim"| dm["Aplica applyDarkModeFilter / DARK_THEME_FILTER"]
    dark -->|"Não"| draw["Desenha no Canvas 2D"]
    dm --> draw
    draw --> fim(["Fim"])
```

---

## 5.5 Diagrama de sequência — alternância do filtro pelo atalho `Alt + C`

Ordem das chamadas desde o teclado do usuário até a atualização do canvas e do seletor de cores.

**Em palavras simples:** o usuário aperta `Alt + C`, o `ActionManager` reconhece o atalho em `actionToggleAccessiblePalette`, muda a flag `accessiblePaletteEnabled` no `AppState`, o `renderElement` percebe que a chave de cache mudou (`prev.accessiblePalette !== next`), gera novas formas/imagens filtradas sem alterar os dados originais e atualiza o `ColorPicker`.

**Como ler:** as colunas são os participantes; as setas de cima para baixo mostram a ordem temporal exata.

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuário
    participant AM as ActionManager
    participant ACT as actionToggleAccessiblePalette
    participant APP as App / AppState
    participant RE as renderElement
    participant SC as ShapeCache
    participant CF as colors.ts
    participant CP as ColorPicker

    U->>AM: Pressiona Alt + C
    AM->>ACT: keyTest(event) -> true
    AM->>ACT: perform(elements, appState)
    ACT-->>APP: accessiblePaletteEnabled = !atual
    APP->>RE: Re-renderiza com renderConfig.accessiblePalette
    RE->>RE: Checa prevElementWithCanvas.accessiblePalette
    RE->>SC: generateElementShape(element, renderConfig)
    SC->>CF: applyAccessiblePaletteFilter(stroke / background)
    CF-->>SC: Cor acessível (elemento original intacto)
    SC-->>RE: ElementShape atualizado
    opt Elemento é imagem e filtro ativo
        RE->>CF: daltonizeDeuteranopiaImageData(data)
    end
    RE-->>U: Canvas redesenhado
    APP->>CP: Passa accessiblePalette atualizado
    CP->>CF: applyColorFilters(color, opts)
    CP-->>U: Amostras do seletor atualizadas
```

---

## Correspondências entre diagramas e código

| # | Elemento do diagrama | Elemento concreto no código (`[L]`) |
|---|---|---|
| 1 | `App` e propagação de `accessiblePalette` (5.2, 5.5) | `packages/excalidraw/components/App.tsx:2673`, `:2700` |
| 2 | `AppState.accessiblePaletteEnabled` (5.2, 5.5) | `packages/excalidraw/types.ts:378`; valor padrão e persistência em `packages/excalidraw/appState.ts:87`, `:238` |
| 3 | `actionToggleAccessiblePalette` e atalho `Alt + C` (5.2, 5.5) | `packages/excalidraw/actions/actionToggleAccessiblePalette.tsx:10-35`; registro em `packages/excalidraw/actions/shortcuts.ts:14`, `:63` |
| 4 | `ShapeCache` e `_generateElementShape` (5.2, 5.4, 5.5) | `packages/element/src/shape.ts:88-184` (`ShapeCache`), `:846-878` (`_generateElementShape`) |
| 5 | `ExcalidrawElementWithCanvas` e invalidação por `accessiblePalette` (5.2, 5.4, 5.5) | `packages/element/src/renderElement.ts:210-221`, `:753-758` |
| 6 | Daltonização de imagens em `drawElementOnCanvas` (5.4, 5.5) | `packages/element/src/renderElement.ts:583-672` (`shouldDaltonizeImage`, `try/catch` CORS) |
| 7 | `ColorFilters` (`colors.ts`) (5.2, 5.4, 5.5) | `packages/common/src/colors.ts:310` (`ACCESSIBLE_COLOR_PALETTE`), `:393` (`ACCESSIBLE_COLOR_MAP`), `:405` (`applyAccessiblePaletteFilter`), `:447` (`daltonizeDeuteranopiaRgb`), `:468` (`daltonizeDeuteranopiaImageData`) |
| 8 | `ColorPicker` sincronizado ao filtro (5.2, 5.5) | `packages/excalidraw/components/ColorPicker/ColorPicker.tsx:293-297`, `TopPicks.tsx`, `PickerColorList.tsx`, `ShadeList.tsx`, `CustomColorList.tsx` |
| 9 | Pacotes `@excalidraw/*` e `excalidraw-app` (5.3) | `package.json:5-9` (`workspaces`) e diretórios `packages/common/`, `packages/element/`, `packages/excalidraw/`, `packages/math/`, `packages/utils/`, `excalidraw-app/` |
