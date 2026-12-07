# Roteiro de Apresentação (8 a 10 minutos) — Excalidraw

Cobertura exata dos **12 tópicos** da Seção 11 do enunciado:

| Slide | Tópico | Pontos-chave para apresentar | Tempo |
|---|---|---|---|
| **1** | Capa | *Software Archaeology — Excalidraw*, nomes da dupla, CSI412 / UFOP, link do fork. | 20s |
| **2** | **1. Software e problema** | Quadro branco virtual *hand-drawn*, colaborativo E2E no navegador; MIT License; `@excalidraw/excalidraw` v0.18.0; React 19, TypeScript, Vite, RoughJS, Socket.IO. | 45s |
| **3** | **2. Usuários e JTBD** | Mariana (Arquiteta de Software), Lucas (Estudante com Deuteranopia — persona da evolução) e Desenvolvedor Integrador (`npm`). | 45s |
| **4** | **3. Processo de desenvolvimento** | Monorepo `packages/*`, 4.165 commits, refatorações do `App.tsx` (`#12197`, `#12258`), 12 workflows CI/CD. Análise crítica: Incremental + XP/Ágil + Reuso. | 1min |
| **5** | **4. Requisitos** | 4 RF + 4 RNF (destaque para WCAG 3:1 e privacidade local em `appState.ts`) + HU01–HU04 com cenários *Dado/Quando/Então*. | 50s |
| **6** | **5. Evidências** | Mostrar `package.json`, `LICENSE`, `colors.ts`, `shape.ts`, `renderElement.ts` e o resultado do `demo.ps1`. | 45s |
| **7** | **6. UML** | Exibir os diagramas gerados em `04-uml/imagens/` (Contexto, Pacotes, Classes, Atividades e Sequência do `Alt + C`) ligados ao código. | 1min |
| **8** | **7. Evolução identificada** | Vermelho (`#e03131`) e verde (`#2f9e44`) colidem na deuteranopia; preenchimentos, cores customizadas e imagens não tinham filtro acessível. | 45s |
| **9** | **8. MVP** | Filtro visual *display-only* (`Alt + C`) com paleta Okabe & Ito + daltonização de imagens/cores customizadas; fora do MVP: protanopia/tritanopia e exportação filtrada. | 45s |
| **10** | **9. Análise de impacto** | 3 pacotes alterados (`common`, `element`, `excalidraw`), zero impacto em servidor/BD, `tsc --noEmit` limpo e 121/121 testes passando. | 45s |
| **11** | **10. Implementação (Demo ao vivo)** | Abrir Excalidraw (`yarn start`) com formas vermelhas/verdes + placa de Ishihara, ligar *Deuteranopia* no DevTools (`Ctrl+Shift+P` → Rendering) e apertar **`Alt + C`**! | 1min 15s |
| **12** | **11. Questões éticas & 12. Uso de IA** | Ética: acessibilidade/WCAG, privacidade E2E/local e licença MIT. IA (`ia.md`): apoio verificado no código/testes, descarte de `Shift+Alt+P` e limites honestos. | 45s |
