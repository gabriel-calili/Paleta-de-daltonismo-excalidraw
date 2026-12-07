# `ia.md` — Registro de uso de Inteligência Artificial

> **Em palavras simples:** este arquivo registra com honestidade como a IA foi utilizada no trabalho, quais prompts foram enviados, o que foi descartado e como **cada informação foi verificada diretamente no código-fonte, no Git e nos testes**. Conforme a Seção 9, resposta de IA **não** constitui evidência do projeto.

## 1. Ferramenta utilizada
- **Antigravity** (assistente de engenharia de software integrado ao ambiente local, utilizando modelos Gemini / Claude conforme configuração da sessão), com acesso à leitura de arquivos, busca no código, execução de comandos no terminal e verificação de imagens.

## 2. Objetivos do uso

| # | Objetivo | Seção do trabalho |
|---|---|---|
| 1 | Investigar a implementação prévia da paleta acessível no fork e verificar se o filtro funcionava | 3, 6, 7 |
| 2 | Expandir o filtro de deuteranopia para preenchimentos, notas adesivas, cores customizadas e imagens | 6, 7 |
| 3 | Definir atalho de teclado compatível sem conflito com o navegador Brave (`Alt + C`) | 7 |
| 4 | Analisar o documento do trabalho (CSI412), modelar os 5 diagramas UML em Mermaid e organizar as pastas seguindo o padrão de referência | 5, 10 |
| 5 | Apoiar a instalação e teste do `@mermaid-js/mermaid-cli` (`mmdc`) e automação de script de verificação | 5, 7 |

## 3. Principais prompts

| Origem | Prompt (resumo fiel) |
|---|---|
| Dupla | *"estamos fazendo um filtro de deuteranopia para usuários do excalidraw, mas não sei se está funcionando, queria adicionar um filtro para que pessoas com deuteranopia consigam ver as diferenças nas cores e demonstrar o impacto ao professor"* |
| Dupla (resposta) | Optou por expandir o filtro para cobrir também cores de fundo (preenchimento) e demais tons da paleta, não só os 5 traços padrão. |
| Dupla | *"Ele está funcionando com imagens também?"* → *"sim para trabalhar verde com vermelho a gente consegue fazer isso na tela inteira do excalidraw, para conseguir por exemplo fazer com que pessoas com deuteranopia consigam ver essa imagem"* (com placa de Ishihara anexada). |
| Dupla | *"só preciso que isso funcione da mesma forma em todas as shapes possíveis"* |
| Dupla | *"Coloque um atalho pra mim"* → *"Shift alt p já faz coisas no brave, precisamos de um comando diferente"*. |
| Dupla | *"analise esse documento [PDF CSI412] ... organize as pastas ... instale o mermaid ... organize exatamente no padrão do repositório trabalho-raylib em uma nova branch"*. |

## 4. Resultados utilizados (e como foram verificados)

| Resultado da IA | Como foi verificado no próprio software (`[L]`, `[GH]`, `[M]`) |
|---|---|
| Diagnóstico do filtro anterior e expansão de `ACCESSIBLE_COLOR_MAP` | Verificado em `packages/common/src/colors.ts:310-426`, `packages/element/src/shape.ts:88-184,846-878` e `packages/element/src/renderElement.ts:478-497`. |
| Daltonização de imagens e cores customizadas (`daltonizeDeuteranopiaRgb` / `ImageData`) | Verificado em `colors.ts:447-480`, `renderElement.ts:583-664` e validado com testes unitários em `colors.test.ts:470-523` (`[M]`). |
| Atalho `Alt + C` sem conflito no Brave | Verificado por busca `git grep` em `packages/excalidraw/actions/` e testes em `colorTargets.test.ts` + `shortcuts.test.tsx`. |
| Instalação e validação dos diagramas UML com Mermaid (`mmdc`) | Todos os 5 blocos Mermaid de `04-uml/04-uml.md` foram exportados para PNG via `mmdc.cmd` (`12.2.0`) sem erros de sintaxe e ligados ao código por `arquivo:linha`. |
| Fatos do repositório (`01-software.md`, `02-evolucao-e-processo.md`, `03-requisitos.md`) | Verificados diretamente em `package.json`, `excalidraw-app/package.json`, `LICENSE`, `.github/workflows/`, `git log`, `git rev-list --count HEAD` e contagens locais. |

## 5. Resultados descartados ou corrigidos durante o trabalho

| O que foi proposto/observado | Por que foi descartado ou ajustado | Correção aplicada |
|---|---|---|
| Filtro inicial cobrindo apenas os 5 hexes exatos de `DEFAULT_ELEMENT_STROKE_PICKS` | Não alterava preenchimentos, notas adesivas, cores customizadas nem imagens. | Expandido para toda a `COLOR_PALETTE`, `stickynote`, `applyAccessiblePaletteFilter` com fallback RGB e `daltonizeDeuteranopiaImageData`. |
| Atalho `Shift + Alt + P` | Conflitava com comando nativo no navegador **Brave** usado pelo estudante. | Substituído por **`Alt + C`** após verificar via `git grep` que não colidia com nenhuma ação do Excalidraw. |
| Organização inicial direto na raiz (`01-discovery/`..`08-ia/` modificando `README.md` raiz) | Preferiu-se isolar o trabalho dentro de `trabalho-excalidraw/` mantendo o `README.md` do Excalidraw intacto, no mesmo padrão de referência. | Estrutura movida para `trabalho-excalidraw/` e `README.md` raiz restaurado. |
| Nome de branch literal `"Trabalho prático finalizado"` | O Git rejeitou espaços no nome (`fatal: 'Trabalho prático finalizado' is not a valid branch name`). | Após confirmação com o usuário, adotou-se `trabalho-pratico-finalizado`. |
| Chamada direta de `mmdc` e `npx` no PowerShell | Bloqueados pela política de execução de scripts `.ps1` do Windows. | Documentado uso de `mmdc.cmd` e invocação via `node ./node_modules/...`. |

## 6. Limites honestos (o que a IA **não** fez)
- **Não** validou a escolha do Excalidraw junto ao professor.
- **Não** preencheu dados pessoais do segundo integrante nem executou a revisão do Pull Request pelo outro integrante (`06-implementacao/REVISAO.md`).
- **Não** abriu o Pull Request na interface web do GitHub (o `gh` CLI não está instalado na máquina; o texto pronto do PR está em `06-implementacao/PR_DESCRIPTION.md`).
- **Não** executou a suíte completa de todos os 152 arquivos de teste nem testes E2E no Playwright; executou `tsc --noEmit` completo no monorepo e os 4 arquivos de teste ligados diretamente a cores, formas, ações e atalhos (`121/121` passaram).
