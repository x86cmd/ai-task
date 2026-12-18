# Convenções da FastBuilt (perfil fast)

Complementa `../convencoes.md`. As regras estão em `padroes-frontend.md` (F*), `padroes-api.md` (A*), `padroes-testes.md` (T*); as lições de review ficam na base de conhecimento e saem pelo `buscar.py` (ver o passo 4–5 da SKILL). No plano, "Regras que se aplicam" lista só os IDs relevantes (ex. `padroes F5, padroes A1, T1` e `base G3, A2, R1`).

## Arquivo novo ou existente — exemplos do projeto

A review já cobrou "controller novo desnecessário" e "arquivo de teste novo desnecessário" (api#1263). Exemplos dos critérios de `../convencoes.md`:
- outra informação do usuário logado → junto de `UsersController.getUserData`, rota `/self/data`;
- ação nova no reembolso → controller `refund_request`;
- teste novo → no repo, junto do vizinho, e vai na PR (`tdd.md`, T3); ajuste em teste existente → no `*.test.js` desse domínio (T3);
- o front chama um recurso que já tem `services/<Recurso>API.js` → método novo nesse arquivo;
- sistema externo novo → arquivo de serviço próprio, como `services/whatsapp/gupshup.js`, `services/openAI/`;
- componente com ciclo de vida próprio → arquivo na pasta da tela, como `CustomerArea/ReleaseNotes/`;
- o candidato é de outro módulo (ex. endpoint de filas dentro de reembolso) → arquivo novo.

Arquivo novo segue o vizinho do mesmo tipo: export nomeado no front (F5, mesmo que o vizinho antigo use `export default`), estrutura de controller do `padroes-api.md`, registro de rota no `app.js` só se for router novo.

## O que o script confere com `PERFIL=fast`

Nas **linhas adicionadas** em relação ao `homolog`: `styled-components` (F1), `className` + `style` na mesma linha (F3), `export default` (F5), `console.log`/`console.error` (F7), `it(` em teste (T2) → **reprova**; SQL cru `sequelize.query`/`Sequelize.literal` (A11) → **aviso**.

## Checklist manual

- [ ] comentários desnecessários (F9, A14)
- [ ] `const` usada uma vez / helper desnecessário (F10, A12, A13)
- [ ] `try/catch` com `log` e `handleControllerError` na API (A6); `try/catch/finally` + `toast.error` no front (F6, F7)
- [ ] `.Role` ou `.NoPermissionRequired` no handler novo (A1); filtro por `company_id` (A3)
- [ ] variáveis em inglês, mensagens ao usuário em PT-BR
- [ ] lições de review listadas no plano não se repetem
