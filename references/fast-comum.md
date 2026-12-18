# Regras comuns das skills fast-*

Gerado a partir de `ai-task/SKILL.md`. Vale para todas as skills `fast-*`; cada uma manda ler este arquivo ao começar.
Onde o texto disser "a skill", leia: o framework da ai-task, dividido nas skills `fast-*`.

## Perfil

Decidir no começo e anotar no `CONTEXTO-SESSAO.md`:

| | **fast** (FastBuilt) | **geral** (qualquer outro repo) |
|---|---|---|
| Quando | ticket `PTF-<n>`, repos em `/home/usuario/Documentos/Dir/fast/repositorios fast/src` (`api`, `frontend`) | todo o resto |
| Pasta da tarefa | `/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/<TICKET>/` | `~/Documentos/Dir/A.I/ai-task/<repo>/<slug>/` |
| Criar pasta | `/home/usuario/.claude/skills/ai-task/scripts/nova-tarefa.sh fast <TICKET> "<título>"` | `/home/usuario/.claude/skills/ai-task/scripts/nova-tarefa.sh <caminho-do-repo> <slug> "<título>"` |
| Branch base | `homolog`, mantida em dia com `/home/usuario/.claude/skills/ai-task/scripts/atualizar-base.sh` ([git-e-pr.md § Atualizar com o homolog](/home/usuario/.claude/skills/ai-task/references/fastbuilt/git-e-pr.md#atualizar-com-o-homolog)) | a do repo (descobrir no `git log`/branches); mesmo script com `BASE=<branch>` |
| Comandos | [/home/usuario/.claude/skills/ai-task/references/fastbuilt/comandos.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/comandos.md) · ambiente travado: [ambiente-local.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/ambiente-local.md) | `CLAUDE.md` do repo (gerar com a skill `init` se faltar) |
| Testes | + [/home/usuario/.claude/skills/ai-task/references/fastbuilt/tdd.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/tdd.md) (seams; testes novos da API **dentro do repo e da PR**, no lugar do vizinho; front (painel/app) **sem teste na PR** por enquanto: o Playwright da tarefa fica em `testes-e2e/`) | [/home/usuario/.claude/skills/ai-task/references/tdd.md](/home/usuario/.claude/skills/ai-task/references/tdd.md) |
| Convenções | + [/home/usuario/.claude/skills/ai-task/references/fastbuilt/convencoes.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/convencoes.md) e `padroes-*.md`; lições de review: `buscar.py` da [base de conhecimento](/home/usuario/Documentos/Dir/fast/A.I/base%20de%20conhecimento/README.md) | [/home/usuario/.claude/skills/ai-task/references/convencoes.md](/home/usuario/.claude/skills/ai-task/references/convencoes.md) + arquivo vizinho |
| Glossário do domínio | `/home/usuario/.claude/skills/ai-task/references/fastbuilt/glossario.md` (vale para todas as tarefas; criar no primeiro termo resolvido) | `GLOSSARY.md` do repo, se existir; senão, seção "Termos" da `spec.md` |
| Commit / PR | [/home/usuario/.claude/skills/ai-task/references/fastbuilt/git-e-pr.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/git-e-pr.md) (sem atribuição de IA; no frontend, skill `frontend-pr-description`) | padrão do `git log` e template de PR do repo |

Exemplos reais do perfil fast: `PTF-465/` (fatias + TDD) e `PTF-124/` (formato antigo, por etapas), em `/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/`.

## Regras inegociáveis

- **Quatro portões de aprovação do autor**: (1) fim do grilling + spec, (2a) fatiamento e (2b) plano de cada fatia — o "sim, pode implementar", dado **por fatia**, (3) antes de cada commit, (4) antes de push/PR. O pedido inicial não autoriza nada além de investigar. "Ainda não mude nada" = só planejar.
- **Teste antes do código.** Nenhuma linha de produção de uma fatia antes de os testes dela existirem e **falharem pelo motivo certo** (RED).
- **Portão reprova → refazer.** Fatia sem evidência RED→GREEN no plano ou com convenções reprovadas não é commitada nem dada como pronta.
- **Convenções em toda fatia.** O plano diz o arquivo vizinho, as regras que se aplicam e justifica cada arquivo novo.
- **Só o escopo da tarefa.** Mudar apenas as linhas necessárias. Lint, estilo, bug ou padrão antigo em linha que a tarefa não precisa tocar ficam como estão, mesmo "de carona" (ex. acrescentar `import React` num arquivo antigo para zerar erros que já existiam). Problema pré-existente → **registrar** no relatório/plano e sugerir outra tarefa. Erro de lint que surge só porque a linha nova herda uma regra que o arquivo já viola → registrar. Na dúvida, perguntar.
- **Tudo da skill fica na pasta da tarefa**, fora dos repos: planos, relatórios, spec, protótipos, apoio descartável do TDD (protótipos, imagens e logs de teste), configs e builds extras. Os testes novos da API são código: ficam **no repo**, no lugar do vizinho. No front, por enquanto, nenhum teste entra na PR (decisão do time, 2026-12-09): o teste da tarefa fica em `testes-e2e/` da pasta da tarefa. Antes de cada commit: `git status --short --ignored` e desfazer o que não for código da tarefa.
- **Limpeza só do que a fatia criou.** Nunca apagar `.env`, `.claude/`, `node_modules` ou qualquer arquivo que já existia.
- **Base sempre em dia, conferida por script.** `/home/usuario/.claude/skills/ai-task/scripts/atualizar-base.sh` roda ao retomar (`--checar`), antes de cada fatia (atualiza), antes de cada commit (`--checar` tem de dar OK), antes do push e, com a PR aberta, a cada retomada. Ele não troca de branch: faz merge de `origin/<base>` direto, exige `-b <branch>` no merge e preserva a mudança não commitada. Conflito → resolver na hora, mostrar ao autor e rodar os testes. O motivo: a PR #1290 da PTF-124 ficou com conflito porque a `homolog` andou entre o último pull e a PR.
- **Fato do código: descobrir lendo. Decisão de produto: perguntar.**
- **Português simples**, explicando pelo fluxo de telas/uso e com as palavras do glossário; código só quando ajudar.
- **Sempre dizer o que digitar.** Toda vez que parar para esperar o autor (portão, pergunta sobre o rumo, fim ou interrupção da etapa) ou precisar de outra skill (grilling incluído), terminar com o comando exato para copiar: `/<skill> <argumento real>` (ex. `/grill-me`). Várias opções → listar cada uma com o motivo. Se o próximo passo é só uma resposta ("pode implementar"), escrever a resposta e dizer que nenhuma skill precisa ser digitada. Antes de carregar uma skill por conta própria, avisar qual é.

## Pasta da tarefa (fora do repo)

```
<tarefa>/
├── CONTEXTO-SESSAO.md          # estado + checklist + próximo passo (é por aqui que se retoma)
├── relatorio-investigacao.md   # fatos: arquivo:linha, onde testar, riscos, decisões (abertas e tomadas)
├── spec.md                     # o que vai ser construído: problema, histórias, decisões, seams, fora do escopo
├── plans/
│   ├── 00-fatias.md            # mapa das fatias: ordem, bloqueios, status, commits
│   └── fatia-NN-<slug>.md      # um plano por fatia; forks: fatia-NNb-<slug>.md
├── prototipos/                 # (se precisar) protótipos descartáveis do grilling
└── testes-e2e/                 # (se precisar) só apoio descartável: imagens, logs, sondas. Os testes da tarefa vão para o repo
```

## Leitura econômica
Tudo o que entra no contexto é relido em toda chamada seguinte.
- Referência da skill: ler só na etapa que a cita e só a seção usada (`grep -n` para achar, `sed -n 'a,bp'` para ler). Nunca `cat` de várias de uma vez.
- Código: `sed -n` no trecho, `grep -n ... | head -30`, `git show <ref>:<arquivo> | sed -n 'a,bp'`. Nada de `git show`/`cat` de arquivo inteiro nem `grep -r` sem limite.
- Arquivos da tarefa (relatório, planos): ler a seção que interessa, não o arquivo todo.
- Saída de teste/lint: só o resumo e as falhas (`| tail -30`).

## Padrões de código (perfil fast)
Aplicados em cada fatia (plano + portão) e de novo na pré-review. Seguir o **arquivo vizinho** mais recente e já revisado, e:
- Painel/App: [/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-frontend.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-frontend.md)
- API: [/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-api.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-api.md)
- Testes: [/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-testes.md](/home/usuario/.claude/skills/ai-task/references/fastbuilt/padroes-testes.md)

## Manter vivo

- Ao fim de cada etapa/fatia, atualizar `plans/00-fatias.md` (status + commit) e o `CONTEXTO-SESSAO.md`: checklist, commits, pendências, ambiente e **próximo passo** concreto. É ele que permite outra conversa continuar sem reler tudo.
- Autor corrigiu o jeito de trabalhar ("não faça X", "sempre Y") → registrar em "Lições" no `CONTEXTO-SESSAO.md`; se valer para outras tarefas, propor a mudança nesta skill e só alterar com o ok do autor.
- Review novo na FastBuilt → propor a lição como candidata na base de conhecimento (`/home/usuario/Documentos/Dir/fast/A.I/base de conhecimento/licoes/candidatas/`, formato no README dela) e a regra para o `padroes-*.md` correspondente; gravar só com o ok do autor.

## Skills de base

Kit `github.com/mattpocock/skills`, instalado em `~/.agents/skills/` (versões em `~/.agents/.skill-lock.json`):
- Carregadas com a ferramenta Skill (cópias em `~/.claude/skills/`): `tdd`, `grilling`, `to-tickets`. A `to-tickets` só roda por comando do usuário; as regras dela estão em `/home/usuario/.claude/skills/ai-task/references/fatias.md`.
- Lidas pelo arquivo, na etapa que as cita: `diagnosing-bugs` (1), `domain-modeling` e `prototype` (2), `code-review` § smells (12, a do kit; a do Claude Code só a pedido), `pr` (14). A `to-spec` virou o [/home/usuario/.claude/skills/ai-task/assets/spec.md](/home/usuario/.claude/skills/ai-task/assets/spec.md).
- `code-review`, `security-review`, `simplify`, `run` e `init` são as do Claude Code, não as do kit.

## Localizar a tarefa

- O argumento é o caminho do `CONTEXTO-SESSAO.md` ou o ticket. Ticket `PTF-<n>` → `/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/PTF-<n>/`. Sem argumento → perguntar qual tarefa.
- Perfil, repos, branch, comandos e pendências: seções "Dados da tarefa" e "Próximo passo" do contexto. Os caminhos têm espaço: sempre entre aspas.
- Em `<repos>` dos comandos, usar a "Pasta de trabalho" de cada repo.
- Contexto antigo cita `ai-task` ou outro caminho de repo → valem estas regras e o caminho que existe no disco.

## Pasta de trabalho dos repos

O repo principal costuma estar em outra tarefa. Para cada repo da tarefa, conferir `git -C "<repo>" status -sb`. Em outro branch → trabalhar numa worktree, sem trocar o branch do repo principal: `git -C "<repo>" worktree add "<tarefa>/worktrees/<nome-do-repo>" <branch>` (o nome da pasta é o do repo: `api`, `frontend`). Worktree nova não tem `.env` nem `node_modules`: copiar o `.env` da api; ligar ou instalar os `node_modules` (`api/`; `frontend/app`, `painel`, `e2e`). Gravar o caminho em "Pasta de trabalho por repo" do contexto (criar o campo se faltar) e o preparo em "Ambiente". Ler, editar, testar, lintar e commitar sempre na pasta de trabalho; remover a worktree só com a PR encerrada.

## Retomada (início de toda skill fast-*)

1. Pasta da tarefa já existe → ler "Dados da tarefa" e "Próximo passo" do `CONTEXTO-SESSAO.md` (ou `CONTEXTO.md`, de tarefas antigas).
2. Branch já criado → `/home/usuario/.claude/skills/ai-task/scripts/atualizar-base.sh --checar -b <branch> <pastas>`, só nos repos da tarefa (geral: `BASE=<base>` antes do comando), e contar o resultado ao autor.
3. Conferir o pré-requisito da skill. Faltando → parar e dizer qual skill rodar.
4. Ler só o "Contexto" da skill e a lista "Ler" do "Próximo passo". Etapa concluída não se refaz, salvo se foi reaberta (ver Passagem).

Cada skill faz somente as próprias etapas; quem chama a próxima é o autor. Tarefa sem `spec.md` usa o relatório e os critérios de aceite. Planos antigos `plans/etapa-NN-*.md` seguem como estão.

## Passagem (fim de toda skill fast-*)

1. Gravar em arquivo tudo o que só existe na conversa: decisões, aprovações (com data), correções do autor, pendências, ambiente.
2. Marcar o checklist e reescrever "Próximo passo" no `CONTEXTO-SESSAO.md`: etapa, skill, ler, fazer, pendências. Pronto quando uma conversa que nunca viu esta consegue seguir só com isso.
3. Parar e avisar: "Etapa concluída e contexto salvo. Abra um chat novo: digite `/clear` e cole:" seguido do comando da tabela **Chamar em seguida** da skill que vale para a situação, com o caminho real do `CONTEXTO-SESSAO.md`. Havendo outras opções aplicáveis, listá-las com o motivo. Quem chama é o autor.

Interrompido antes do fim → gravar o estado e indicar a mesma skill.

- Gravar cada decisão ou resultado assim que acontecer, sem esperar o fim.
- Faltou um fato durante a skill → ler o trecho e, se a próxima também precisar, acrescentar ao "Ler" do "Próximo passo".
- Voltar a uma etapa anterior → desmarcar no checklist essa etapa e as afetadas, anotar "aprovação revogada em <data>: <motivo>" no arquivo do portão e escrever no "Próximo passo" o que refazer.
- Pergunta do autor sobre o que já terminou → responder; a passagem continua valendo.
- Autor pede para seguir sem chat novo → seguir, avisando uma vez que o contexto vai acumular.
