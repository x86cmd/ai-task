# Ambiente local — problemas já vistos

| Sintoma | Causa | Solução |
|---|---|---|
| API não sobe / teste falha ao importar `@node-saml/passport-saml` | Pacote faltando no `node_modules` | `npm install --no-save @node-saml/passport-saml@5.1.0` (sem mexer no `package-lock.json`) |
| 500 inesperado ao gravar | Coluna do banco local diferente da migration (ex. `user_request_notification_count.service_request_id` NOT NULL apesar da migration `20251002105001`) | Conferir a coluna; `ALTER TABLE ... MODIFY <coluna> INT(11) NULL` |
| Funcionalidade não aparece no app | Falta `company_config` da empresa (ex. `showRefundRequest` para o card "Reembolso") | Criar a config no banco local |
| Skill `grilling` / `grill-me` sumiu | Symlink quebrado | Reinstalar de `github.com/mattpocock/skills` |

Sempre anotar no `CONTEXTO-SESSAO.md` da tarefa o que foi alterado no banco local e os dados de teste usados (empresa, unidade, token).

## Testes da API: "table is full" no sync

O banco de testes `mariadb-inmemory` guarda os dados num tmpfs de 512 MB. Depois de muitas execuções ele enche (`docker exec mariadb-inmemory df -h /var/lib/mysql` perto de 100%, log com `error 28` / `The table ... is full`) e o Global Setup falha no `sync` antes de rodar qualquer teste. Correção: `docker restart mariadb-inmemory` (o contêiner é só de testes; o setup recria o banco a cada execução).

## Testes demorados: mostrar progresso

Rodar em segundo plano com `--verbose` (Jest) e saída num log no scratchpad; passar ao autor o `tail -f <log>` para acompanhar noutro terminal. O Global Setup da API leva ~1 min antes do primeiro teste. **Sempre `--forceExit`** no Jest da API (o script `test:ci` também usa): sem ele o processo fica preso nas conexões do banco depois do último teste e o shell nunca termina. Em comando de fundo, começar com `cd <caminho absoluto do repo> &&` — sem isso o `npx` roda fora do repo e baixa outro Jest.

## Shell do autor: `cp` interativo

O `cp` é alias de `cp -i` e trava esperando confirmação em comando não interativo. Usar `command cp -f` (ou escrever o arquivo direto com Write/python).
