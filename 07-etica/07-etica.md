# 8 — Ética e responsabilidade

> **Em palavras simples:** ética na engenharia de software é responder *"quais impactos minhas decisões técnicas causam nas pessoas que usam este sistema?"*. Analisamos 3 temas com evidências reais do Excalidraw, detalhando o **problema** e a **responsabilidade do engenheiro de software**:
> 1. **Acessibilidade e inclusão visual:** cores padrão vermelho-verde excluem ou prejudicam usuários com deuteranopia.
> 2. **Privacidade e proteção de dados:** salas colaborativas E2E e preferências locais não podem vazar dados pessoais ou de saúde.
> 3. **Licenciamento MIT e transparência:** modificações em fork e uso de IA exigem atribuição honesta e respeito à licença.

---

## 1 — Acessibilidade e inclusão visual (Daltonismo / Deuteranopia)

### O problema
- **Dependência exclusiva de cor verde-vermelho:** `DEFAULT_ELEMENT_STROKE_PICKS` (`packages/common/src/colors.ts:239-245`) combina `#e03131` (vermelho) e `#2f9e44` (verde), e `DEFAULT_ELEMENT_BACKGROUND_PICKS` (`:248-254`) combina `#ffc9c9` e `#b2f2bb` `[L]`. Para pessoas com deuteranopia, esses pares ficam perceptualmente próximos.
- **Lacuna de contraste e imagens:** antes da intervenção, o repositório não verificava contraste mínimo gráfico (WCAG 2.x SC 1.4.11 = 3:1) nas escolhas rápidas, e imagens raster/SVG exibidas no quadro não passavam por nenhum filtro de acessibilidade (`packages/element/src/renderElement.ts:579-650` `[L]`).
- **Impacto social:** estudantes e profissionais daltônicos enfrentam barreira para interpretar fluxogramas (ex.: verde = aprovado, vermelho = erro), gráficos e imagens didáticas em ambientes educacionais e corporativos.

### Responsabilidade do engenheiro de software
1. **Projetar inclusão desde o núcleo:** tratar acessibilidade e critérios objetivos (como razão de contraste WCAG) como requisito de qualidade, não como detalhe estético opcional.
2. **Adaptar sem segregar:** implementar filtros não destrutivos (*display-only*), permitindo que usuários daltônicos leiam e editem o quadro sem impor alterações visuais forçadas ou quebrar exportações da equipe.
3. **Validar com casos reais:** testar não só cores isoladas da paleta, mas também preenchimentos, notas adesivas, cores personalizadas e imagens com simulação de visão deficiente.

---

## 2 — Privacidade e segurança em colaboração e preferências locais

### O problema
- **Exposição acidental de salas colaborativas:** o Excalidraw oferece colaboração em tempo real criptografada ponta a ponta (`README.md:18`, `excalidraw-app/collab/Collab.tsx`) usando `socket.io-client` e `firebase` (`excalidraw-app/package.json:32,38` `[L]`). Se o link completo da sala (incluindo a chave de criptografia) for compartilhado indevidamente em prints, chats públicos ou logs, terceiros passam a acessar o conteúdo do quadro.
- **Telemetria e dados sensíveis de acessibilidade:** a aplicação web inclui `@sentry/browser` (`excalidraw-app/package.json:30` `[L]`), e preferências de acessibilidade (`accessiblePaletteEnabled`) revelam indiretamente uma condição visual do usuário caso fossem gravadas em arquivos `.excalidraw` exportados ou transmitidas para servidores.

### Responsabilidade do engenheiro de software
1. **Minimização de dados (*Privacy by Design*):** manter chaves de criptografia exclusivamente no lado do cliente e restringir preferências pessoais de acessibilidade ao armazenamento local do navegador (`accessiblePaletteEnabled: { browser: true, export: false, server: false }` em `packages/excalidraw/appState.ts:238` `[L]`).
2. **Degradação segura (*fail-safe*):** ao manipular pixels de imagens via `getImageData`, tratar falhas de origem cruzada (CORS) com `try/catch` (`renderElement.ts:655-668` `[L]`) sem expor exceções internas nem interromper a sessão do usuário.
3. **Transparência sobre limites:** informar claramente o que é salvo localmente versus sincronizado em servidor.

---

## 3 — Licenciamento Open Source (MIT) e atribuição honesta

### O problema
- **Obrigação de preservação de direitos:** o Excalidraw é licenciado sob a **MIT License** (`LICENSE:1-21` `[L]`), que permite uso comercial, modificação e redistribuição, mas exige manter o aviso de copyright (`Copyright (c) 2020 Excalidraw`) e o texto da licença em todas as cópias ou partes substanciais do software.
- **Risco em forks acadêmicos e uso de IA:** modificar um repositório livre sem registrar claramente quais trechos pertencem ao projeto original e quais foram criados pela dupla (e com auxílio de IA) compromete a transparência acadêmica e as boas práticas da comunidade open source.

### Responsabilidade do engenheiro de software
1. **Respeitar integralmente a licença:** preservar `LICENSE` intacto e manter os direitos dos autores originais.
2. **Marcar claramente as modificações:** manter o relatório em repositório dedicado (`gabriel-calili/Paleta-de-daltonismo-excalidraw`) e a pasta `trabalho-excalidraw/` no fork, com commits descritivos na branch da intervenção e registro completo em `08-ia/ia.md`.
3. **Ser honesto sobre o que foi testado e o que ficou pendente:** declarar explicitamente que a validação automatizada rodou em Windows via Vitest/TypeScript (`121/121` testes) e que a revisão do segundo integrante e os testes E2E completos do monorepo não foram executados integralmente nesta entrega.
