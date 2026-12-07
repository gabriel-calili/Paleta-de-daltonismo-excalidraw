# Relatório do Trabalho Prático — Software Archaeology (Excalidraw)

> Este repositório reúne **exclusivamente os documentos, diagramas UML, análises e evidências** do trabalho prático de **CSI412 – Engenharia de Software I** (UFOP/ICEA/DECSI, 2026/2, Prof. Igor Muzetti Pereira).  
> O código-fonte completo da intervenção experimental está no fork [`GabrielFontesDev/excalidraw`](https://github.com/GabrielFontesDev/excalidraw) (branches `feat/seletor-paleta` e `trabalho-pratico-finalizado`).

| | |
|---|---|
| **Integrantes** | `Gabriel Fontes` (`@GabrielFontesDev`) · `Gabriel Calili Nunes Biciate` (`@gabriel-calili`) |
| **Repositório do relatório** | https://github.com/gabriel-calili/Paleta-de-daltonismo-excalidraw |
| **Software analisado** | **Excalidraw** — quadro branco virtual colaborativo (*hand-drawn*) |
| **Projeto original** | https://github.com/excalidraw/excalidraw |
| **Licença do projeto** | MIT License (`LICENSE`) |
| **Versão analisada** | `@excalidraw/excalidraw` **`0.18.0`** (`packages/excalidraw/package.json`) + `master` no commit base `9fbeaed5` |
| **Fork com a intervenção** | https://github.com/GabrielFontesDev/excalidraw (branches `feat/seletor-paleta` e `trabalho-pratico-finalizado`) |
| **Pull Request** | Em preparação no fork (`GabrielFontesDev/excalidraw`: `trabalho-pratico-finalizado` / `feat/seletor-paleta` → `master`; texto em [`06-implementacao/PR_DESCRIPTION.md`](06-implementacao/PR_DESCRIPTION.md)) |

## Objetivo do trabalho

Assumir o papel de uma equipe que entra em um projeto existente: compreender o software, seus usuários, requisitos, código, processo de desenvolvimento e histórico e justificar tecnicamente e implementar experimentalmente uma pequena evolução.

## Resumo da proposta de evolução

**Problema (evidência):** as combinações padrão de cores do Excalidraw (`DEFAULT_ELEMENT_STROKE_PICKS` em `packages/common/src/colors.ts:239-245` e `DEFAULT_ELEMENT_BACKGROUND_PICKS` em `:248-254`) usam vermelho (`#e03131` / `#ffc9c9`) e verde (`#2f9e44` / `#b2f2bb`) que colidem para pessoas com **deuteranopia**. Além disso, a paleta padrão não trazia verificação de contraste WCAG e imagens raster/SVG ou cores customizadas no canvas não tinham adaptação acessível.

**Proposta:** adicionar um **filtro visual não destrutivo** ("Paleta para daltonismo", atalho **`Alt + C`**) que mapeia a `COLOR_PALETTE` para tons baseados na paleta de **Okabe & Ito** (garantindo contraste mínimo **3:1** nos traços, WCAG 2.x SC 1.4.11) e aplica **daltonização matemática** em cores personalizadas e imagens renderizadas no canvas, sem alterar os elementos salvos nem exportações.

**Intervenção experimental (pasta `06-implementacao/`):** 6 commits na branch `feat/seletor-paleta` + branch consolidada `trabalho-pratico-finalizado`, integrados em `@excalidraw/common`, `@excalidraw/element` e `@excalidraw/excalidraw`, validados com `tsc --noEmit` e **121 verificações** no Vitest (4 arquivos de teste).

## Como executar a intervenção

Pré-requisitos: Node.js `>=18.0.0` e Yarn (`1.22.22`).

```bash
# 1) Na raiz do repositório, instalar dependências
yarn install

# 2) Rodar o editor em modo desenvolvimento (excalidraw-app)
yarn start

# 3) Verificar tipagem TypeScript em todo o monorepo
node ./node_modules/typescript/bin/tsc --noEmit

# 4) Rodar os testes relacionados à intervenção
node ./node_modules/vitest/vitest.mjs run packages/common/src/colors.test.ts packages/element/tests/shape.test.ts packages/excalidraw/tests/colorTargets.test.ts packages/excalidraw/tests/shortcuts.test.tsx
```

Detalhes da demonstração ao vivo (incluindo emulação de deuteranopia no DevTools) estão em [`06-implementacao/README.md`](06-implementacao/README.md).

## Estrutura do repositório

| Pasta | Conteúdo | Seção do enunciado |
|---|---|---|
| [`01-discovery/`](01-discovery/01-software.md) | O que é o software, personas e JTBD | 3.1 |
| [`02-processo/`](02-processo/02-evolucao-e-processo.md) | Evolução, práticas e processos de software | 3.2 |
| [`03-requisitos/`](03-requisitos/03-requisitos.md) | Requisitos, histórias de usuário e cenários | 4 |
| [`04-uml/`](04-uml/04-uml.md) | 5 diagramas UML + correspondências com o código | 5 |
| [`05-evolucao/`](05-evolucao/05-evolucao.md) | Proposta, MVP e análise de impacto | 6 |
| [`06-implementacao/`](06-implementacao/README.md) | Implementação, testes, demo, PR e revisão | 7 |
| [`07-etica/`](07-etica/07-etica.md) | Questões éticas e responsabilidade | 8 |
| [`08-ia/`](08-ia/ia.md) | Uso de IA (`ia.md`) | 9 |
| [`Slide/`](Slide/ApresentaçãoEngenhariaDeSoftware.pdf) | Apresentação em slides (PDF padrão UFOP) | 11 |

## Convenção de evidências

Cada afirmação traz sua origem:

- **`[L]`** = verificado no código/arquivos locais do snapshot (`arquivo:linha`).
- **`[GH]`** = verificado no GitHub / histórico Git (commit/PR/issue).
- **`[M]`** = medido/executado por nós (typecheck, testes, contagens no código).
