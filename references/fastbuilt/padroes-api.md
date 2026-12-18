# Padrões — API

Levantados em 40+ PRs com review (2026-10-15). O número entre parênteses é a PR onde foi cobrado.

| # | Regra | Origem |
|---|---|---|
| A1 | **Permissão via `.Role`** no fim do controller (`Controller.fn.Role = RefundActions.actions.ManageRefundsAction.value`), não `if` manual | #1023 |
| A2 | Rotas: `router.post(path, AuthService.authorize, Controller.fn)` | `routes/refund_request/index.js` |
| A3 | **Sempre filtrar por `company_id`** (`where: { guid, company_id: req.current_company.id }`) | #993 |
| A4 | Desestruturar `req.params`/`req.body`/`req.query` no topo; validar presença logo depois | #1023, #1271 |
| A5 | **`transaction` só com múltiplas escritas**, aberta depois das validações/leituras | #1023 |
| A6 | `try/catch` com `log(req, l => l.error(err))`, `await transaction?.rollback()`, `handleControllerError(err, { defaultMessage })` | #1023, #1253 |
| A7 | Logs de auditoria (`info`) nos caminhos de decisão relevantes | #1253 |
| A8 | Datas com **`moment`** | #1023 |
| A9 | Status HTTP corretos (201 criação, 400 validação, 404 não encontrado) | #895 |
| A10 | Mensagens de erro claras, em PT-BR; **uma validação por `if`** | #892, #1274 |
| A11 | **Usar o ORM**; `Sequelize.literal`/SQL cru só em último caso | #1263 |
| A12 | **Não criar helper/função desnecessário**; reaproveitar o que já existe | #1263, #1259, #1253, #1264 |
| A13 | Evitar `const` desnecessária; **variáveis em inglês** | #1263, #1270 |
| A14 | Evitar comentários desnecessários | #1263 |
| A15 | Performance: nada de query repetida/pesada nem `findAll` sem filtro forte | #1259, #1263 |
| A16 | Vínculo (ex. reembolso ↔ chamado): **não permitir desvincular**; validar mesma unidade | #993 |
| A17 | Bloquear 2ª execução de ação que não faz sentido repetir (histórico duplicado) | #1023 |
| A18 | Migrations: sem `transaction` em `addColumn` simples; `createTable` já é idempotente; incluir FK/`references` | #885, #895, #892 |
| A19 | **Biome** (`biome.json`): tab, aspas duplas, `noUnusedVariables` = error | `biome.json` |

## Cuidados recorrentes

- **Dado vindo do app público** (autenticado só pelo `token` da unidade): validar unidade, empresa e estado no backend.
- **Função com outros chamadores** (ex. `createServiceRequest` com `asService`/integrações): mudança tem de ser *opt-in* (só ativa quando o parâmetro novo vier).
- Seguir o padrão de erro da própria função (ex. `if (asService) throw` + `return res.status(...)`).

## Exemplo: handler no molde de `requestApprovalAgain`

```js
async releaseSomething(req, res) {
	const { refund_guid } = req.params;
	let transaction;
	try {
		const rf = await RefundRequests.findOne({
			where: { guid: refund_guid, company_id: req.current_company.id },
			include: [RefundRequests.RefundStatus],
		});
		if (!rf) return res.status(404).send({ message: "Reembolso não encontrado" });

		transaction = await sequelize.transaction();
		// escritas...
		await transaction.commit();
		return res.status(200).send({ success: true });
	} catch (err) {
		log(req, (l) => l.error(err));
		await transaction?.rollback();
		return handleControllerError(err, { defaultMessage: "..." });
	}
},

RefundRequestController.releaseSomething.Role = RefundActions.actions.ManageRefundsAction.value;
```
