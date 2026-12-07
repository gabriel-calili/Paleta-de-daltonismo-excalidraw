# Uso de IA generativa

**Ferramenta:** Antigravity (modelos Gemini / Claude integrados ao ambiente de desenvolvimento).

**Objetivo:** Apoiar o entendimento e a revisão do código-fonte do Excalidraw (`packages/common`, `packages/element` e `packages/excalidraw`) e ajudar a identificar o fluxo de renderização e filtragem de cores, além de auxiliar na expansão do filtro de deuteranopia (preenchimentos, cores customizadas, imagens e atalho `Alt + C`), elaboração de testes unitários e diagramas UML.

**Principais prompts:**
- Pedidos de análise sobre o funcionamento prévio do filtro de paleta acessível no repositório e como demonstrar seu impacto para deuteranopia.
- Solicitações para expandir o filtro de paleta acessível para cores de fundo/preenchimento, demais tons da paleta, todas as shapes e imagens (ex.: placa de Ishihara).
- Pedidos de definição e ajuste de atalho de teclado para alternar o filtro sem conflitar com o navegador Brave (`Alt + C`).
- Solicitações de conferência sobre a arquitetura, requisitos, correspondências com os diagramas UML e organização da documentação do trabalho.

**Resultados utilizados:**
- Identificação do pipeline *display-only* em `packages/element/src/shape.ts` (`ShapeCache`) e `packages/element/src/renderElement.ts`, preservando os elementos originais e as exportações.
- Expansão de `ACCESSIBLE_COLOR_MAP` em `packages/common/src/colors.ts` para todas as famílias cromáticas da `COLOR_PALETTE` e implementação de `daltonizeDeuteranopiaRgb` / `daltonizeDeuteranopiaImageData` para cores customizadas e imagens.
- Implementação do atalho `Alt + C` em `actionToggleAccessiblePalette.tsx` e `shortcuts.ts`, além dos testes unitários em `colors.test.ts`, `shape.test.ts` e `colorTargets.test.ts`.
- Estruturação dos 5 diagramas UML em Mermaid ligados diretamente aos módulos do projeto.

**Resultados descartados / ajustados:**
- **Versão inicial restrita a 5 cores:** o mapeamento original cobria apenas os 5 traços padrão (`DEFAULT_ELEMENT_STROKE_PICKS`) e foi descartado como solução final por não contemplar preenchimentos, notas adesivas, cores customizadas nem imagens.
- **Atalho `Shift + Alt + P`:** inicialmente configurado, foi descartado por conflitar com atalho nativo do navegador Brave, sendo substituído por `Alt + C`.
- **Execução direta de `npx` / `mmdc` no PowerShell:** bloqueada pela política de execução `.ps1` do Windows, sendo ajustada para `node ./node_modules/...` e `mmdc.cmd`.

**Verificação das informações:** As explicações e sugestões da IA foram conferidas diretamente no código-fonte (`package.json`, `LICENSE`, `colors.ts`, `shape.ts`, `renderElement.ts`, `appState.ts` e `.github/workflows/`), no histórico do Git (`git log` / `git show`) e pela execução local do `tsc --noEmit` (sem erros) e da suíte Vitest (`4` arquivos, `121/121` testes aprovados), além da verificação visual no navegador sob simulação de deuteranopia. Os diagramas e a documentação foram revisados pelos alunos.
