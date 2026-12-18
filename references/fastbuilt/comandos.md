# Comandos de verificação

`<api>` e `<frontend>` são a **pasta de trabalho** de cada repo, anotada no `CONTEXTO-SESSAO.md` (worktree ou repo principal). Nunca presumir o repo principal.

## Testes API (Jest)

O Jest não fecha sozinho → `--forceExit`. Rodar em **background**.

```bash
cd "<api>" && npm test -- <arquivo.test.js> --forceExit
# só os novos:
cd "<api>" && npm test -- <arquivo.test.js> --forceExit -t "<trecho do nome>"
```

## Testes Painel (Playwright)

Faz build de produção do painel (demora alguns minutos na 1ª vez; depois reaproveita o servidor aberto). Rodar em **background**.

Specs da tarefa ficam em `frontend/e2e/tests/painel/` (no repo):

```bash
cd "<frontend>/e2e" && npm run test:painel -- tests/painel/<nome>.spec.ts
# só um teste:
cd "<frontend>/e2e" && npm run test:painel -- tests/painel/<nome>.spec.ts -g "<trecho do nome>"
```

Antes de rodar: porta 5173 livre (`ss -ltn | grep :5173`; ocupada → parar, o Playwright testaria o servidor de outra pasta). Depois: `git -C "<frontend>" status --short` mostra só os arquivos da fatia (spec incluído), sem `playwright-report-painel/`, `test-results/` nem `node_modules`.

A linha de resumo para a evidência é a última do reporter `list` (ex. `3 failed` / `3 passed (40s)`).

## Portão TDD

```bash
~/.claude/skills/ai-task/scripts/portao-tdd.sh "/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/<TICKET>/plans/fatia-NN-<slug>.md"
```

## Lint

| Onde | Comando |
|---|---|
| API (Biome) | `cd "<api>" && npx biome lint <arquivos>` |
| Painel (ESLint 9 + `.eslintrc`) | `cd "<frontend>/painel" && ESLINT_USE_FLAT_CONFIG=false ./node_modules/.bin/eslint <arquivo>` |
| App (ESLint 7) | `cd "<frontend>/app" && ./node_modules/.bin/eslint <arquivos>` |

Os arquivos já têm erros/warnings antigos. **Só importa o que for novo.** Para comparar, **contar** os problemas antes e depois (não esconder o stderr: o ESLint 9 do painel **não tem** `-f unix` e falha em silêncio com `2>/dev/null`):

```bash
ESLINT_USE_FLAT_CONFIG=false ./node_modules/.bin/eslint <arquivo> 2>&1 | grep -cE "^ +[0-9]+:[0-9]+ +(error|warning) "
```

Arquivo antigo sem `import React` (regra `react/react-in-jsx-scope` = erro): cada JSX novo herda o erro que o arquivo já tem. **Não** acrescentar o import (fora do escopo, decisão do autor em 2026-10-23): registrar no plano "lint de `<arquivo>`: N antes → M depois, mesma regra pré-existente". Erro de outra regra causado pela linha nova → corrigir na própria linha nova.

Lint do "antes", sem `git stash` (o stash é compartilhado entre worktrees e o `pop` pode trazer o de outra tarefa): `git -C "<pasta>" show HEAD:<arquivo> | <linter> --stdin --stdin-filename <arquivo>`.

## Cuidados no zsh

- Não usar `echo =====` (o zsh tenta executar).
- Lista de arquivos para o eslint: passar como array, não como uma string só.

Problemas de ambiente (banco, dependências): [ambiente-local.md](ambiente-local.md).
