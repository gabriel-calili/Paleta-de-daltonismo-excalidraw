# 3.2 — Como o Excalidraw evoluiu e como é desenvolvido

> **Em palavras simples:** observando o histórico real do repositório (4.165 commits), destacamos 4 marcos claros de evolução: (1) a organização em **monorepo modular** (`packages/*`), (2) a **refatoração contínua do `App.tsx`** para reduzir acoplamento, (3) **entregas incrementais rápidas** via PRs focados (como carregamento sob demanda do Firebase/Mermaid e minimapa), e (4) **automação pesada em CI/CD** (12 workflows verificando testes, tipos, lint, traduções e tamanho do bundle).
> Comparando com os modelos estudados na disciplina, o Excalidraw segue fortemente **Desenvolvimento Incremental**, práticas técnicas de **XP / Manifesto Ágil** e **Reuso** sistemático — e não segue Cascata, Scrum formal nem Modelo Spotify.

## Acontecimentos relevantes da evolução (com evidências)

### A1 — Modularização em Monorepo (`workspaces` em `packages/*`)
- **O que mudou `[L]`:** o projeto separa a aplicação web (`excalidraw-app/`) dos pacotes internos e publicáveis em `packages/`: `common`, `element`, `excalidraw`, `math`, `utils`, `laser-pointer` e `fractional-indexing` (`package.json:5-9`).
- **Por que importa:** permitiu que `packages/common` concentrasse regras puras de cores e filtros, enquanto `packages/element` cuida de geometria/canvas e `packages/excalidraw` cuida da UI e ações — exatamente a separação que possibilitou nossa evolução sem acoplar UI ao núcleo de renderização.

### A2 — Refatoração contínua e redução de acoplamento no `App.tsx`
- **Evidências `[GH]`:**
  - Commit `e283f724`: `refactor(editor): move the clipboard out of App into AppClipboard (app.clipboard) (#12197)`
  - Commit `e65eca99`: `refactor(editor): app.selection, and the rest of the selection tool out of App (#12258)`
  - Commit `d3a9c2a1`: `fix(packages/excalidraw): complete cross-document runtime ownership (#11997)` (reforçado em `AGENTS.md` `[L]` para não usar globais como `document`/`window` diretamente).
- **Leitura crítica:** mesmo com milhares de commits, a equipe dedica PRs exclusivamente para limpar dívida técnica e extrair responsabilidades de classes grandes.

### A3 — Evolução incremental de funcionalidades e otimização de carregamento
- **Evidências `[GH]`:**
  - Commit `1d4dc2c0`: `feat(editor): Lazy load and don't precache Firebase, lazy load mermaid (#12274)`
  - Commit `14bb42ed`: `feat(editor): lay Mermaid diagrams out with Pele (mermaid-to-excalidraw v3) (#12480)`
  - Commit `1440f2d2`: `feat(editor): minimap + zoom menu (#12605)`
  - Commit `9e9621b8`: `feat(editor): text auto-resize: resize from the editor, Alt+W toggle (#12634)`
- **Leitura crítica:** cada nova funcionalidade ou otimização chega como PR pequeno, focado e verificável por testes.

### A4 — Automação de qualidade, traduções e releases no GitHub Actions
- **Evidências `[L]`:** 12 arquivos em `.github/workflows/`:
  - `test.yml` (executa `yarn install` e `yarn test:app` em `push` na `master`)
  - `test-coverage-pr.yml`, `lint.yml`, `semantic-pr-title.yml`, `size-limit.yml`, `stats.yml`, `locales-coverage.yml`, `autorelease-excalidraw.yml`, `build-docker.yml`, `publish-docker.yml`, `sentry-production.yml`, `cancel.yml`.
- **Leitura crítica:** o repositório automatiza não só testes e lint, mas também cobertura de traduções (`locales-coverage.yml`) e tamanho de bundle (`size-limit.yml`).

---

## Como o projeto é desenvolvido (práticas observadas)

| Prática | Evidência |
|---|---|
| **PRs pequenos com título semântico** | Quase todos os commits referenciam um PR (`#12664`, `#12654`, `#12646`, `#12638`) com prefixo semântico (`feat`, `fix`, `refactor`) validado por `.github/workflows/semantic-pr-title.yml` `[L][GH]`. |
| **Portão completo de qualidade local** | Script `test:all` em `package.json:72` encadeia `tsc` (`test:typecheck`), `eslint --max-warnings=0` (`test:code`), `prettier --list-different` (`test:other`) e `vitest` (`test:app --watch=false`) `[L]`. |
| **Suíte ampla de testes** | **152** arquivos de teste (`.test.ts`/`.test.tsx`) cobrindo `common`, `element` e `excalidraw`, além de `playwright` no `package.json:34` `[L][M]`. |
| **Documentação para contribuidores** | Diretório `dev-docs/` baseado em Docusaurus e instruções específicas em `AGENTS.md` `[L]`. |

---

## Relação crítica com processos de software

> Análise crítica: o Excalidraw não segue integralmente nenhum modelo rígido de livro-texto, mas combina traços fortes de modelos iterativos e reuso.

| Conceito | Aderência | Evidência e análise crítica |
|---|---|---|
| **Desenvolvimento Incremental** | **Alta** | Funcionalidades chegam em incrementos independentes por PR (`#12605` minimap, `#12634` auto-resize, `#12480` Mermaid v3) `[GH]`, sem precisar congelar todo o sistema por meses antes de liberar valor. |
| **Extreme Programming (XP) / Manifesto Ágil** | **Alta** | Forte presença de práticas técnicas de **XP**: refatoração contínua (`#12197`, `#12258`), integração contínua (`.github/workflows/test.yml`, `lint.yml`), padrão de código automatizado (ESLint/Prettier) e rede de 152 arquivos de teste `[L][M]`. Já em relação ao **Scrum**, não há artefatos de sprints ou cerimônias formais no repositório. |
| **Reuso de Software** | **Alta** | Monorepo dividido em `@excalidraw/common`, `@excalidraw/element`, `@excalidraw/math` e `@excalidraw/utils` (`package.json:5-9`) + uso de bibliotecas consolidadas (`RoughJS`, `tinycolor2`, `Radix UI`, `Jotai`) `[L]`. **Crítica:** exige cuidado para não criar dependências circulares entre pacotes e para manter compatibilidade com integradores npm. |
| **Cascata / RUP / Modelo Spotify** | **Baixa / Nula** | Não há fases sequenciais rígidas (Cascata), artefatos formais do RUP nem estrutura visível de squads/tribos (Spotify) nos arquivos do repositório. |
