# Padrões — Frontend (painel / app)

Levantados em 40+ PRs com review (2026-10-15). O número entre parênteses é a PR onde foi cobrado.

| # | Regra | Origem |
|---|---|---|
| F1 | **Não usar `styled-components`** em código novo; usar `className` (CSS/SASS) ou **props do `Box`** | #559, #565, #616, #901 |
| F2 | Preferir **props do `Box`** a `style={{}}`; `style` só se não houver prop | #559, #563, #616 |
| F3 | **Não misturar `className` e `style`** no mesmo elemento | #901 |
| F4 | Condicional mobile/desktop via `className`, não repetindo `style` com `isMobile` | #565 |
| F5 | **Sem `export default`** — export nomeado | #892, #901 |
| F6 | Chamada de API em **função com `try/catch/finally`**, não `.then` dentro de `useEffect` | #901, #563, #565 |
| F7 | Erro de API → **`toast.error`** com a mensagem do backend; nada de `console.error` solto | #563, #565 |
| F8 | **Reaproveitar helpers existentes** (ex. `formatAsBrDate`) | #901 |
| F9 | **Evitar comentários** desnecessários | #901, #1263 |
| F10 | Evitar `const` intermediária usada uma vez só; evitar `...other` sem uso | #563, #892 |
| F11 | Preferir **desabilitar + tooltip** a **esconder** ação (confirmar com produto) | #878 |
| F12 | Extensibilidade: "e se surgir um tipo novo?" → evitar listas fixas no código | #901 |
| F13 | Nomes significativos (ex. `sacIdentification`) | #993, #565 |
| F14 | ESLint (`eslint:recommended` + `react/recommended`), **indentação 4 espaços** | `.eslintrc` |

Outras convenções: mensagens ao usuário em PT-BR; variáveis em inglês; seguir o **arquivo vizinho** mais recente e já revisado.

## Exemplo: ação assíncrona num menu do chat (painel)

Molde de `submitRequestApprovalAgain` em `painel/src/pages/refund/ConversationRefund.js`:

```js
async function doSomething() {
    setLoading(true);
    try {
        const result = await RefundAPI.doSomething(refund.guid);
        if (!result.success) {
            toast.error(handleValidationErrorMessage(result));
            return;
        }
        toast.success("...");
        await reloadMsg();
        reloadList?.();
    } catch {
        toast.error("...");
    } finally {
        setLoading(false);
    }
}
```

Item de menu: `<MenuItem>` de `@szhsin/react-menu`, ícone MUI com `className="margin-0-5"` + texto.
