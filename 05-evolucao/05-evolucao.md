# 6 — A evolução proposta: filtro de visualização e daltonização para deuteranopia

> **Em palavras simples:** o Excalidraw padrão usa combinações de vermelho e verde que ficam muito parecidas para quem tem **deuteranopia**, e não oferecia adaptação para preenchimentos, cores customizadas ou imagens. A nossa evolução cria um **filtro visual não destrutivo** ("Paleta para daltonismo", atalho **`Alt + C`**) que troca a paleta para tons de **Okabe & Ito** e daltoniza cores customizadas e imagens no canvas, sem alterar os arquivos originais nem os colaboradores.

## 6.1 Proposta

| Campo | Conteúdo |
|---|---|
| **Problema** | A paleta padrão do Excalidraw usa combinações de vermelho e verde (`#e03131` vs. `#2f9e44` nos traços; `#ffc9c9` vs. `#b2f2bb` nos preenchimentos) que colidem perceptualmente na **deuteranopia**, além de não adaptar cores customizadas ou imagens (como gráficos e placas de Ishihara). |
| **Usuário afetado** | **Persona 2** (estudantes, professores e profissionais com deuteranopia) que leem ou criam diagramas no editor, sem afetar a **Persona 1** ou **3** que colaboram no mesmo quadro. |
| **Evidência** | (1) `DEFAULT_ELEMENT_STROKE_PICKS` (`packages/common/src/colors.ts:239-245`) e `DEFAULT_ELEMENT_BACKGROUND_PICKS` (`:248-254`) usam `red` e `green` padrão `[L]`. (2) Não existiam helpers de verificação de contraste WCAG no `colors.ts` `[L]`. (3) Em `renderElement.ts:579-650` original, imagens aplicavam apenas `DARK_THEME_FILTER`, sem filtro de acessibilidade `[L]`. |
| **Solução proposta** | (a) Helpers WCAG (`getContrastRatio`, `meetsContrast`) e `ACCESSIBLE_COLOR_PALETTE` (Okabe & Ito) em `@excalidraw/common`; (b) `ACCESSIBLE_COLOR_MAP` cobrindo as 5 tonalidades de todas as famílias cromáticas da `COLOR_PALETTE` + nota adesiva padrão; (c) `daltonizeDeuteranopiaRgb` e `daltonizeDeuteranopiaImageData` para cores customizadas e imagens no canvas; (d) ação `actionToggleAccessiblePalette` (`Alt + C`, Preferências e Command Palette) com persistência somente no navegador. |
| **Benefício esperado** | Usuários com deuteranopia conseguem diferenciar traços, preenchimentos, notas adesivas, cores personalizadas e imagens com autonomia, sem modificar os dados do arquivo nem prejudicar colaboradores. |
| **Prioridade** | **Alta.** Justificativa: impacto direto em acessibilidade e inclusão (WCAG 2.x SC 1.4.11) com risco técnico mínimo por ser *opt-in* e *display-only*. |

## 6.2 MVP

**O que foi desenvolvido**
- `packages/common/src/colors.ts` — `getContrastRatio`, `meetsContrast`, `ACCESSIBLE_COLOR_PALETTE`, `ACCESSIBLE_ELEMENT_STROKE_PICKS`, `ACCESSIBLE_COLOR_MAP`, `applyAccessiblePaletteFilter`, `applyColorFilters`, `daltonizeDeuteranopiaRgb`, `daltonizeDeuteranopiaImageData`.
- `packages/element/src/shape.ts` e `renderElement.ts` — integração do filtro no cache (`ShapeCache`, `ExcalidrawElementWithCanvas`), em formas, textos, notas adesivas (`stickynote`) e imagens (com fallback `try/catch` para CORS).
- `packages/excalidraw/` — `actionToggleAccessiblePalette` com atalho **`Alt + C`** (substituindo `Shift+Alt+P`, que conflitava com o navegador Brave), estado `accessiblePaletteEnabled` em `AppState` (`browser: true, export: false, server: false`), menu Preferências (`DefaultItems.tsx`), Command Palette, traduções (`en.json` e `pt-BR.json`) e sincronização do `ColorPicker`.
- Testes automatizados em `colors.test.ts` (103 testes), `shape.test.ts` (9 testes), `colorTargets.test.ts` (8 testes) e `shortcuts.test.tsx` (1 teste) — **121 verificações**.

**Valor entregue:** em um atalho (`Alt + C`) ou clique no menu, todo o canvas (formas, notas, textos, seletor e imagens) se adapta para leitura sob deuteranopia preservando 100% da compatibilidade com exportações e sessões colaborativas.

**Fora do MVP (e por quê)**

| Item | Motivo |
|---|---|
| Perfis dedicados para protanopia e tritanopia | A paleta Okabe & Ito já auxilia múltiplos perfis e a daltonização focou em deuteranopia (deficiência verde-vermelho mais frequente) para manter a UI simples no MVP. |
| Simulador de daltonismo embutido na interface do Excalidraw | Para demonstrar o impacto ao professor, o emulador nativo de visão do Chrome/Edge DevTools (*Rendering → Emulate vision deficiencies: Deuteranopia*) já simula o olho humano sobre a página inteira sem duplicar código no app. |
| Opção de exportar PNG/SVG já com o filtro aplicado | Mantivemos o filtro estritamente *display-only* (`!isExporting`) para garantir que arquivos exportados não alterem a identidade visual dos diagramas da equipe. |

**Justificativa das escolhas:** (1) reutilizar o mesmo padrão de `applyDarkModeFilter` evita mutar o estado dos elementos; (2) combinar tabela curada (Okabe & Ito) para a paleta com daltonização matemática para imagens e cores customizadas cobre 100% dos tipos de elementos; (3) escolher `Alt + C` evita conflitos com navegadores como o Brave.

## 6.3 Análise de impacto

| Área | Impacto | Detalhe |
|---|---|---|
| **Classes / caches** | **Moderado** | `ShapeCache` (`shape.ts:88-184`) e `ExcalidrawElementWithCanvas` (`renderElement.ts:210-221`, `:753-758`) incluíram `accessiblePalette` na chave de cache. |
| **Pacotes / módulos** | **3 pacotes** | `@excalidraw/common` (`colors.ts`), `@excalidraw/element` (`shape.ts`, `renderElement.ts`) e `@excalidraw/excalidraw` (`App.tsx`, `appState.ts`, `actions/`, `ColorPicker/`, `textWysiwyg.tsx`). |
| **Componentes de UI** | **Baixo / isolado** | Novo checkbox em `DefaultItems.tsx`, entrada na `CommandPalette.tsx` e prop `accessiblePalette` em `ColorPicker` e subcomponentes. |
| **Banco de dados / servidor** | **Nenhum** | `accessiblePaletteEnabled` tem `{ browser: true, export: false, server: false }` (`appState.ts:238`); nada é enviado ao servidor de colaboração. |
| **APIs internas** | **Retrocompatível** | Campo opcional `accessiblePalette?: boolean` em `StaticCanvasRenderConfig`; novas funções exportadas em `@excalidraw/common`. |
| **Interfaces / traduções** | **Pequeno** | Nova chave `labels.accessiblePalette` em `locales/en.json` e `pt-BR.json` + exibição do atalho `Alt+C` no menu. |
| **Testes** | **Positivo** | Novos testes em `colors.test.ts`, `shape.test.ts` e `colorTargets.test.ts`; snapshots de `AppState` atualizados com a nova chave (`contextmenu`, `history`, `regressionTests`). |
| **Documentação** | **Repositório dedicado + `trabalho-excalidraw/`** | Documentação completa separada em `01-discovery/` até `08-ia/` + `Slide/`, mantendo o `README.md` raiz do Excalidraw intacto. |
