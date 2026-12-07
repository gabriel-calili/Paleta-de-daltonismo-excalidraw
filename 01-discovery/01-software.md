# 3.1 — O que é o Excalidraw?

> **Em palavras simples:** o Excalidraw é um quadro branco virtual gratuito que roda direto no navegador, com visual de desenho feito à mão (*hand-drawn*), pensado para rascunhar diagramas rapidamente e colaborar em tempo real com criptografia ponta a ponta. Além do site principal (`excalidraw-app`), ele também é distribuído como biblioteca React (`@excalidraw/excalidraw`) sob licença MIT.
> Abaixo estão a **ficha do software**, com a evidência de cada item, e **3 personas** com seus *Jobs to Be Done* (JTBD).

> **Validação da escolha (Seção 2):** `[Preencher: confirmar validação da escolha do Excalidraw pelo professor antes do início da atividade]`

## Ficha do software

| Item | Descrição | Evidência |
|---|---|---|
| **Problema que resolve** | Permitir criar diagramas, wireframes e esboços colaborativos com aparência leve de "desenho à mão", sem precisar instalar programas pesados e com privacidade via criptografia ponta a ponta. | `[L]` `README.md:17-18` ("An open source virtual hand-drawn style whiteboard. Collaborative and end-to-end encrypted.") |
| **Público-alvo** | Desenvolvedores, arquitetos de software, designers, professores, estudantes e equipes distribuídas que precisam comunicar ideias visuais rapidamente. | `[L]` `README.md:8-20`, `packages/excalidraw/locales/` (58 arquivos de idioma `[M]`) |
| **Principais usuários** | (1) Usuários do editor web (`excalidraw-app`); (2) participantes de salas colaborativas E2E; (3) desenvolvedores integradores que embarcam `@excalidraw/excalidraw` via npm. | `[L]` `excalidraw-app/package.json:1-57`, `packages/excalidraw/package.json:8-34`, `examples/` |
| **Principais funcionalidades** | Desenho vetorial *hand-drawn* (retângulos, losangos, elipses, setas, texto, *freedraw*, notas adesivas, frames); inserção e recorte de imagens; seleção de cores; colaboração em tempo real E2E; exportação PNG/SVG/JSON; conversão de Mermaid; acessibilidade visual (evolução da dupla). | `[L]` `packages/element/src/shape.ts:846`, `packages/element/src/cropElement.ts:209`, `excalidraw-app/collab/Collab.tsx`, `packages/excalidraw/scene/export.ts:838`, `packages/common/src/colors.ts:310-465` |
| **Tecnologias** | **TypeScript `5.9.3`**, **React `19.0.0`**, **Vite `5.0.12`**, Yarn Workspaces `1.22.22`, RoughJS, Jotai `2.11.0`, Radix UI, `tinycolor2`, `socket.io-client` `4.7.2`, `firebase` `11.3.1`, `idb-keyval` `6.0.3`, Vitest `3.0.6`, Playwright `1.58.2`, ESLint, Prettier `2.6.2`. | `[L]` `package.json:4-46`, `excalidraw-app/package.json:28-41` |
| **Licença** | **MIT License** (permissiva; permite uso comercial, modificação e distribuição preservando o copyright de 2020 Excalidraw). | `[L]` `LICENSE:1-21`, `README.md:25-26` |
| **Versão/release analisada** | `@excalidraw/excalidraw` **`0.18.0`**, snapshot da branch `master` no commit `9fbeaed5` (`feat(app): rotate promo banner messages per editor load (#12664)`). | `[L]` `packages/excalidraw/package.json:3`; `[GH]` `git log` |
| **Escala do código** | **711** arquivos `.ts`/`.tsx` em `packages/` e `excalidraw-app/`, **152** arquivos de teste (`.test.ts`/`.test.tsx`), **58** arquivos de tradução em `locales/` e **4.165** commits no histórico local. | `[M]` contagem PowerShell e `git rev-list --count HEAD` |

## Personas e *Jobs to Be Done* (JTBD)

### Persona 1 — Mariana, Arquiteta de Software
- **Quem é:** lidera decisões técnicas em equipe remota e precisa rascunhar fluxos durante reuniões rápidas.
- **Evidência:** salas colaborativas em `excalidraw-app/collab/Collab.tsx`, setas com binding e frames (`packages/element/src/shape.ts:846`), atalho `w` para agrupar em frames (`commit 704db680` `[GH]`).
- **JTBD:** *Quando* conduzo uma reunião de design técnico com meu time remoto, *eu quero* desenhar e editar diagramas de componentes em tempo real no navegador, *para que* todos alinhem a arquitetura sem perder tempo configurando ferramentas pesadas.

### Persona 2 — Lucas, Estudante de Computação com Deuteranopia
- **Quem é:** possui deficiência na percepção entre vermelho e verde e estuda diagramas, fluxogramas e imagens compartilhadas por professores.
- **Evidência de dor:** `DEFAULT_ELEMENT_STROKE_PICKS` usa `#e03131` (vermelho) e `#2f9e44` (verde) (`packages/common/src/colors.ts:239-245`), e `DEFAULT_ELEMENT_BACKGROUND_PICKS` usa `#ffc9c9` e `#b2f2bb` (`:248-254`), cores que colidem sob deuteranopia.
- **JTBD:** *Quando* abro um diagrama ou imagem didática com marcações em vermelho e verde, *eu quero* ativar um filtro visual acessível sem alterar o arquivo dos colegas, *para que* eu distinga categorias e estados com autonomia.
- **Relação com a evolução proposta:** esta é a persona central da nossa intervenção (ver `05-evolucao/`).

### Persona 3 — Desenvolvedor Integrador (usa `@excalidraw/excalidraw` via npm)
- **Quem é:** engenheiro que embute o editor do Excalidraw dentro de outra aplicação React/web.
- **Evidência:** `packages/excalidraw/package.json:8-34` exporta `./common/*`, `./element/*`, `./math/*`, `./utils/*` e `.`; diretório `examples/` (`package.json:71`).
- **JTBD:** *Quando* integro um quadro de desenho na minha aplicação web, *eu quero* consumir pacotes bem tipados e isolados (sem depender de variáveis globais do `window`), *para que* o editor funcione com segurança mesmo dentro de iframes ou múltiplos documentos.
- **Evidência de suporte:** regra explícita em `AGENTS.md` e commit `d3a9c2a1` (*complete cross-document runtime ownership (#11997)*) `[L][GH]`.
