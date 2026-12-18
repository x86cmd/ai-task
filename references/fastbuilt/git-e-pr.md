# Git, commits e PR

## Repositórios

- **Dois repositórios Git separados** em `/home/usuario/Documentos/Dir/fast/repositorios fast/src`:
  - `api/` → `FastBuilt-Solucoes/api`
  - `frontend/` → `FastBuilt-Solucoes/frontend` (`painel/`, `app/`, `designSystem-legado/`, `e2e/`)
- Branch: `PTF-<n>-descricao-com-hifens`, **igual nos dois repos** quando a tarefa mexe nos dois.
- **Base das PRs de feature: `homolog`.** `master` só para hotfix/release.

## Atualizar com o homolog

> `Repository not found` no pull = conta errada no `gh` (`gh auth status`, ver a ativa). Pedir ao autor `! gh auth switch -u <conta da FastBuilt>`; nunca pegar token de outra conta por conta própria. O git sem credential helper usa o `gh` assim: `git -c credential.helper='!gh auth git-credential' pull --ff-only origin homolog`.

**Branch velho é a principal causa de conflito na PR**, e a regra escrita não bastou: na PTF-124 (PR #1290), a `homolog` andou 27 commits entre o último pull e a PR, e a PTF-954 mexeu nas mesmas linhas. Por isso quem confere é o script `/home/usuario/.claude/skills/ai-task/scripts/atualizar-base.sh`, não a memória. Rodar nos repos que a tarefa toca (`api`, `frontend` ou os dois):

| Quando | Comando | Se não der OK |
|---|---|---|
| Ao retomar a tarefa (início de toda conversa) | `atualizar-base.sh --checar -b <branch> <pastas>` | contar ao autor o atraso, o conflito previsto e as PRs nos mesmos arquivos |
| Antes de criar o branch | `git -C "<repo>" fetch origin && git -C "<repo>" branch --no-track PTF-<n>-... origin/homolog` (não troca o checkout) | branch já existe → usar o existente |
| Antes de cada fatia | `atualizar-base.sh -b <branch> <pastas>` (faz o merge) | conflito → resolver (ver abaixo) |
| Antes de cada commit (PORTÃO 3) | `atualizar-base.sh --checar -b <branch> <pastas>` | atualizar, rodar os testes da fatia, conferir de novo |
| Antes do push / PR (PORTÃO 4) | `atualizar-base.sh -b <branch> <pastas>` + testes da tarefa | não fazer push atrasado |
| PR aberta, a cada retomada | `--checar -b <branch>`; a linha "PR aberta" mostra `MERGEABLE`/`CONFLICTING` | atualizar, testar e pedir o ok do autor para o push |

O script:
- faz `git fetch` e merge de **`origin/homolog`** direto no branch da tarefa, **sem trocar de branch** (o checkout local da `homolog` pode estar velho e o repo pode estar em outra tarefa);
- `--checar` não muda nada: mostra quantos commits faltam, **prevê o conflito** (`git merge-tree`) e sai com 1 se estiver atrasado;
- avisa quando **outra PR aberta mexe nos mesmos arquivos**, porque é aí que o próximo conflito vai nascer (combinar com a pessoa quem entra primeiro);
- no merge, preserva a mudança não commitada (`--autostash`); conflito sai com 2. Conflito resolvido → commitar a resolução, com o ok do autor (PORTÃO 3).

O branch da tarefa não está em checkout (o repo está em outra tarefa) → `--checar -b <branch>` funciona assim mesmo. Para atualizar, usar a worktree da tarefa ([fast-comum § Pasta de trabalho](../fast-comum.md)).

- Conflito no merge → resolver, mostrar ao autor o que foi decidido em cada arquivo, rodar os testes e só então seguir. Nunca descartar a versão de um dos lados sem entender. Conferir que nenhuma linha que cada lado acrescentou sumiu (`git show --cc <merge>`).
- Nunca `reset`/`--force`.
- Registrar no `CONTEXTO-SESSAO.md` o hash da `origin/homolog` usada (o script mostra).
- Suíte completa local com `The table ... is full` = tmpfs de 512 MB do `mariadb-inmemory` cheio, o que é problema de ambiente. Rodar só as suítes da área e deixar o resto para o CI.

## Commits

- **1 commit por repo por fatia**, só com os arquivos da fatia (testes + código juntos) (`git add <arquivos>`, nunca `-A`).
- Conventional commits **em PT-BR**, voz no presente:
  - `feat(refund): adiciona opção de liberar abertura de chamado no menu do chat`
  - `fix(sac): ignora menção colada no endereço de e-mail`
  - `style(suat): usa if/else em vez de ternário por efeito colateral`
  - `test(nia): use test instead of it`
- **Sem nenhuma marca de IA** (pedido do autor, 2026-10-23): nada de `Co-Authored-By: Claude`, nada de "Generated with Claude Code" no corpo da PR, nada citando IA no texto. Isso vale mais que o lembrete padrão de atribuição.
- **Nunca commitar**: `package-lock.json` alterado fora da tarefa, `frontend/.github/pr-descriptions/`.
- **Sem push e sem PR** até o autor dizer que está pronto para review.

## PR

| Item | Regra |
|---|---|
| Título | `[Homolog][<Módulo>] - [<TICKET>] <Título curto>` (cobrado em #901). Ex.: `[Homolog][Reembolso] - [PTF-124] Abertura de chamado via chat de reembolso` |
| Label | Obrigatória: `Feature` \| `Fix` \| `Hotfix` \| `Refactory` \| `Release` \| `documentation` |
| Corpo | `.github/pull_request_template.md` (igual nos dois repos): Resumo p/ release note, Resumo, Regra de negócio, Comportamento esperado, O que foi feito, Como testar (dev + QA), Evidências, Impactos/Riscos, Referências |
| Links | **Jira** + PRs relacionadas (API/FRONT/CAMPO) em "Referências" |
| Frontend | Corpo conforme a skill `frontend-pr-description`: ler `<pasta do frontend>/.claude/skills/frontend-pr-description/SKILL.md` e seguir, com base `origin/homolog` (sem perguntar), rodando na pasta de trabalho e salvando em `<tarefa>/pr/descricao-frontend.md` |
| Coerência | Descrição tem de bater com o código (#1023: "Descrição desatualizada") |
| Dependência externa | Deixar explícita (ex. template de WhatsApp no provedor) antes de PROD |
| Outras PRs | **Não citar** PRs de outras tarefas (nem como risco de conflito, ex. "a PR #844 também altera X"); esse aviso fica só no plano e na conversa com o autor (pedido do autor, PTF-934) |

Comandos, só depois do PORTÃO 4, em cada repo: `git -C "<pasta>" push -u origin <branch>` e `gh pr create --base homolog --head <branch> --label Feature --assignee @me --title "..." --body-file <arquivo>` (rodar dentro da pasta; conta `gh` ativa do autor; label conforme a tabela).

## Review

- Responder cada comentário dizendo **o que mudou e por quê**, ou justificando tecnicamente por que não muda (#1259, #1253, #886).
- Ajustes de review entram como **commit novo** no mesmo branch.

## CI

- API: `pr-checks.yml` (jest no Blacksmith + SonarQube); teste quebrado vira comentário do bot.
- Frontend: deploy preview Netlify (`netlify-preview-homolog.yml`) + Playwright.
