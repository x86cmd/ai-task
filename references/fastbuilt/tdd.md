# TDD na FastBuilt (perfil fast)

Complementa `../tdd.md` (ciclo, anti-padrões, evidência, portão). Aqui: onde testar em cada camada e o que mockar no projeto.

## Seams deste projeto

| Camada | Seam | Runner | Onde |
|---|---|---|---|
| API | Handler do controller chamado com `req` montado (como os testes existentes), ou a rota HTTP | Jest | **`api/src/controllers/<dominio>/*.test.js`, no repo**, junto do vizinho (ver abaixo) |
| Painel | A tela no navegador, com a API simulada por `page.route` | Playwright | **`<TICKET>/testes-e2e/*.spec.ts`, fora do repo e da PR** (ver abaixo) |
| App | Ainda sem e2e (`e2e/tests/app` vazio) → teste manual descrito no plano + teste da API | — | — |

Comandos para rodar: `comandos.md`.

## Onde ficam os testes (no repo, vão na PR)

Decisão do autor, 2026-11-16 (revoga a de 2026-11-04, PTF-1196, que mantinha os testes fora do repo): o teste novo da tarefa é código do projeto, entra no commit da fatia e na PR.

**Exceção do front (2026-12-09, PTF-1452, o time avisou que o front ainda não tem testes):** o Playwright da tarefa **não** entra na PR. Ele mora em `<TICKET>/testes-e2e/` e roda a partir de lá, copiando o spec para `frontend/e2e/tests/painel/` só durante o ciclo e apagando antes do commit (`git status` sem ele). A PR do front cita o teste manual, não o Playwright. A API continua com os testes no repo e na PR.

- **Painel (Playwright):** `frontend/e2e/tests/painel/<nome>.spec.ts`, ao lado de `version-tooltip.spec.ts`. Importar os helpers por caminho relativo (`./support/sso`). Usa `frontend/e2e/playwright.painel.config.ts` (build do painel em `painel/dist`, ignorado pelo git). Na 1ª vez: `cd frontend/e2e && npm install` e `npx playwright install chromium`; `node_modules` e `playwright-report-painel/` não podem aparecer no `git status`.
- **API (Jest):** `api/src/controllers/<dominio>/<nome>.test.js`, junto do teste vizinho do domínio, seguindo o estilo dele.
- **Pasta da tarefa (`<TICKET>/testes-e2e/`):** apoio descartável (imagens de tela, logs, sondas) e os specs Playwright do painel (exceção do front, acima). Nenhum teste da API mora lá.
- A CI roda os testes novos da API: a PR da API cita o RED e o GREEN deles como evidência.
- Teste existente que a mudança quebrou continua sendo ajustado no próprio arquivo, no mesmo commit.

## O que mockar

- API externa (HubSpot, Gupshup, OpenAI…): mockar o **nosso serviço** que a chama (ex. `services/integrations/hubspot-sdk.js`), com uma função por operação.
- No Playwright: a nossa API inteira via `page.route` (padrão de `e2e/tests/painel/support/sso.ts`) e scripts de terceiros (ex. `js.hs-scripts.com`) com um stub.
- **Não** mockar controllers, models ou helpers nossos. Banco: o de teste, montado pelos controllers reais (T4).
