# Padrões — Testes (API, Jest)

| # | Regra | Origem |
|---|---|---|
| T1 | **Nomes de teste em inglês** (`should ...`) | #1262, #1267 |
| T2 | Usar **`test(...)`**, não `it(...)` (o Biome só declara `describe`/`test`) | #1262 |
| T3 | Ajuste em teste que já existe fica no arquivo de teste do domínio. **Teste novo da tarefa fica no repo, junto do vizinho (API: `<dominio>/<nome>.test.js`; painel: `frontend/e2e/tests/painel/<nome>.spec.ts`) e vai na PR** (`tdd.md`) | autor, 2026-11-16 (revoga a decisão de 2026-11-04) |
| T4 | Sem fixtures/helpers artificiais; **montar o cenário pelos controllers reais** | #1263 |
| T5 | Testar o **fluxo feliz**, não só os erros de validação | #1274 |
| T6 | Não fixar código de erro de um jeito que esconda a mensagem real (ex. 401 x permissão) | #1023 |
| T7 | Teste grande: quebrar em menores ou dar nome bem descritivo | #1254 |
| T8 | Cobrir casos de borda (homônimos, outra unidade, já vinculado) | #1259, #993 |

## Utilitários

`utils/test-utils/test-utils`: `createCompany`, `createBuildingWithUnits`, `callAssertSuccess(fn, req)`, `callAssertError(fn, req, "mensagem", status?)`.

## Arquivos de teste por domínio (conhecidos)

| Domínio | Arquivo |
|---|---|
| Reembolso sem chamado / vínculo | `src/controllers/v1/refund_requests/refund-request-without-sac.test.js` |

Acrescente aqui quando descobrir o arquivo de outro domínio.

Como rodar: ver [comandos.md](comandos.md).

# Padrões — Testes do Painel (Playwright)

| # | Regra | Origem |
|---|---|---|
| T9 | Specs do TDD da tarefa em `frontend/e2e/tests/painel/` (no repo — ver `tdd.md`), nome do teste em inglês descrevendo o comportamento, no estilo de `frontend/e2e/tests/painel/version-tooltip.spec.ts` | autor, 2026-10-23 |
| T10 | **A API nunca sobe:** simular tudo com `page.route` (catch-all primeiro, rotas específicas depois — a última registrada vence) | `support/sso.ts` |
| T11 | Login pelo helper existente `mockSsoApi(page)` + `page.goto('/sso/saml#<token>')`; não criar outro login | `support/sso.ts` |
| T12 | Script de terceiro (ex. HubSpot, Frill) também é fronteira: interceptar a URL e responder um stub que registra as chamadas em `window` | — |
| T13 | Buscar por papel/texto visível (`getByRole`, `getByText`), não por classe CSS | `version-tooltip.spec.ts` |
| T14 | Variável `VITE_*` nova que a tela precisa → `webServer.env` de `frontend/e2e/playwright.painel.config.ts` (mudança de config vai no commit, citada na PR) | autor, 2026-10-23 |
