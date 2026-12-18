---
name: ai-task
description: Conduz uma tarefa de desenvolvimento do pedido à PR, com perfil próprio para a FastBuilt (ticket PTF-<n>, repos api e frontend) — investigação, grilling, spec, fatias verticais, TDD com portão RED→GREEN, portão de convenções, revisão e quatro aprovações do autor, com estado salvo fora do repo. Usar quando o usuário invocar "ai-task" (ou os nomes antigos "tarefa-fast", "seumadruga"), pedir para começar, retomar ou continuar uma tarefa ou ticket PTF, planejar ou fatiar uma feature/correção "do jeito completo", implementar a próxima fatia, revisar os commits da tarefa ou abrir as PRs dela.
disable-model-invocation: true
---

# AI Task — do pedido à PR

Esta skill **encadeia outras skills** na ordem certa e guarda o estado entre elas. Cada skill é carregada no momento da sua etapa, não antes — assim o contexto só leva o que a etapa precisa. As do kit do Matt Pocock que não estão em `~/.claude/skills/` são lidas direto de `~/.agents/skills/<nome>/SKILL.md` (ver [Skills de base](#skills-de-base)).

> **Skill de consulta.** Invocada com uma tarefa → não executar: indicar a `fast-*` do próximo passo. Para executar, o autor chama a skill do bloco: `/fast-1-investigar` (0–1), `/fast-2-spec` (2), `/fast-3-fatiar` (3), `/fast-4-planejar` (4–5), `/fast-5-implementar` (6–11), `/fast-6-revisar` (12–13), `/fast-7-pr` (14–14b). Mudou uma etapa aqui → mudar também na skill `fast-*` correspondente.

## Perfil

Decidir no começo e anotar no `CONTEXTO-SESSAO.md`:

| | **fast** (FastBuilt) | **geral** (qualquer outro repo) |
|---|---|---|
| Quando | ticket `PTF-<n>`, repos em `/home/usuario/Documentos/Dir/fast/repositorios fast/src` (`api`, `frontend`) | todo o resto |
| Pasta da tarefa | `/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/<TICKET>/` | `~/Documentos/Dir/A.I/ai-task/<repo>/<slug>/` |
| Criar pasta | `scripts/nova-tarefa.sh fast <TICKET> "<título>"` | `scripts/nova-tarefa.sh <caminho-do-repo> <slug> "<título>"` |
| Branch base | `homolog`, mantida em dia com `scripts/atualizar-base.sh` ([git-e-pr.md § Atualizar com o homolog](references/fastbuilt/git-e-pr.md#atualizar-com-o-homolog)) | a do repo (descobrir no `git log`/branches); mesmo script com `BASE=<branch>` |
| Comandos | [references/fastbuilt/comandos.md](references/fastbuilt/comandos.md) · ambiente travado: [ambiente-local.md](references/fastbuilt/ambiente-local.md) | `CLAUDE.md` do repo (gerar com a skill `init` se faltar) |
| Testes | + [references/fastbuilt/tdd.md](references/fastbuilt/tdd.md) (seams; testes novos da API **dentro do repo e da PR**, no lugar do vizinho; front (painel/app) **sem teste na PR** por enquanto: o Playwright da tarefa fica em `testes-e2e/`) | [references/tdd.md](references/tdd.md) |
| Convenções | + [references/fastbuilt/convencoes.md](references/fastbuilt/convencoes.md) e `padroes-*.md`; lições de review: `buscar.py` da [base de conhecimento](/home/usuario/Documentos/Dir/fast/A.I/base%20de%20conhecimento/README.md) | [references/convencoes.md](references/convencoes.md) + arquivo vizinho |
| Glossário do domínio | `references/fastbuilt/glossario.md` (vale para todas as tarefas; criar no primeiro termo resolvido) | `GLOSSARY.md` do repo, se existir; senão, seção "Termos" da `spec.md` |
| Commit / PR | [references/fastbuilt/git-e-pr.md](references/fastbuilt/git-e-pr.md) (sem atribuição de IA; no frontend, skill `frontend-pr-description`) | padrão do `git log` e template de PR do repo |

Exemplos reais do perfil fast: `PTF-465/` (fatias + TDD) e `PTF-124/` (formato antigo, por etapas), em `/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas/`.

## Regras inegociáveis

- **Quatro portões de aprovação do autor**: (1) fim do grilling + spec, (2a) fatiamento e (2b) plano de cada fatia — o "sim, pode implementar", dado **por fatia**, (3) antes de cada commit, (4) antes de push/PR. O pedido inicial não autoriza nada além de investigar. "Ainda não mude nada" = só planejar.
- **Teste antes do código.** Nenhuma linha de produção de uma fatia antes de os testes dela existirem e **falharem pelo motivo certo** (RED).
- **Portão reprova → refazer.** Fatia sem evidência RED→GREEN no plano ou com convenções reprovadas não é commitada nem dada como pronta.
- **Convenções em toda fatia.** O plano diz o arquivo vizinho, as regras que se aplicam e justifica cada arquivo novo.
- **Só o escopo da tarefa.** Mudar apenas as linhas necessárias. Lint, estilo, bug ou padrão antigo em linha que a tarefa não precisa tocar ficam como estão, mesmo "de carona" (ex. acrescentar `import React` num arquivo antigo para zerar erros que já existiam). Problema pré-existente → **registrar** no relatório/plano e sugerir outra tarefa. Erro de lint que surge só porque a linha nova herda uma regra que o arquivo já viola → registrar. Na dúvida, perguntar.
- **Tudo da skill fica na pasta da tarefa**, fora dos repos: planos, relatórios, spec, protótipos, apoio descartável do TDD (protótipos, imagens e logs de teste), configs e builds extras. Os testes novos da API são código: ficam **no repo**, no lugar do vizinho. No front, por enquanto, nenhum teste entra na PR (decisão do time, 2026-12-09): o teste da tarefa fica em `testes-e2e/` da pasta da tarefa. Antes de cada commit: `git status --short --ignored` e desfazer o que não for código da tarefa.
- **Base sempre em dia, conferida por script.** `scripts/atualizar-base.sh` roda ao retomar (`--checar`), antes de cada fatia (atualiza), antes de cada commit (`--checar` tem de dar OK), antes do push e, com a PR aberta, a cada retomada. Ele não troca de branch: faz merge de `origin/<base>` direto. Conflito → resolver na hora, mostrar ao autor e rodar os testes. O motivo: a PR #1290 da PTF-124 ficou com conflito porque a `homolog` andou entre o último pull e a PR.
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

- **Retomar:** a pasta existe → **primeiro** `scripts/atualizar-base.sh --checar -b <branch> <repos>` (mostra atraso, conflito previsto, outras PRs nos mesmos arquivos e o estado da PR aberta) e contar o resultado ao autor; depois ler `CONTEXTO-SESSAO.md` (ou `CONTEXTO.md`, de tarefas antigas) e seguir do "Próximo passo", lendo só o que a lista "Ler" dele pede (tarefa antiga sem a lista → montar pela tabela de [Conversas](#conversas)) e sem refazer etapas concluídas. Tarefas antigas citam as skills `tarefa-fast` ou `seumadruga`: são esta skill. Tarefa sem `spec.md` segue sem ela (o eixo Spec da revisão usa o relatório e os critérios de aceite). Planos antigos `plans/etapa-NN-*.md` seguem como estão; fatias novas usam o formato novo.
- **Começar:** pedir o ticket/pedido e a spec, escolher o perfil e rodar `scripts/nova-tarefa.sh`.

## Conversas

Cada chamada do modelo relê a conversa inteira; conversa longa é o maior custo da skill (medido: ~180k de contexto médio, ~50% dos tokens). Por isso **cada bloco abaixo roda numa conversa própria, só com o contexto que ele precisa**. Terminado o bloco, **não começar o seguinte na mesma conversa**, mesmo que o autor tenha acabado de aprovar o portão.

| Conversa | Etapas | Termina quando | Ler, além do `CONTEXTO-SESSAO.md` |
|---|---|---|---|
| A | 0–1 preparar e investigar | relatório pronto | o ticket/pedido e o glossário |
| B | 2 grilling e spec | PORTÃO 1 aprovado | relatório: requisitos, fluxo, riscos e decisões; resumo de pesquisas, se houver; glossário |
| C | 3 fatiar | PORTÃO 2a aprovado | `spec.md`; relatório: onde testar e arquivos prováveis |
| D (uma por fatia) | 4–5 plano da fatia | PORTÃO 2b aprovado | `spec.md`; a fatia no `00-fatias.md`; trechos do relatório sobre ela |
| E (uma por fatia) | 6–11 implementar, conferir, commit | commit feito | o plano da fatia; `spec.md` só nas linhas que o plano cita |
| F | 12–13 revisão e segurança | achados tratados | `spec.md`; `00-fatias.md`; "Revisão final" do último plano |
| G | 14 push e PR | PR aberta | `spec.md`; evidências RED→GREEN e "Revisão final" dos planos |

Referências da skill: só as das etapas do bloco. Faltou um fato durante o bloco → ler o trecho que falta e acrescentá-lo à lista da próxima conversa se ela também precisar.

**Passagem** (obrigatória ao fim de cada bloco, nesta ordem):
1. Gravar em arquivo tudo o que só existe na conversa: decisões, aprovações (com data), correções do autor, pendências, ambiente. O que já está no relatório, na spec ou no plano não se repete.
2. Marcar o checklist e reescrever "Próximo passo" no `CONTEXTO-SESSAO.md`: **etapa**, **ler** (lista exata de arquivos e seções, conforme a tabela), **fazer** e **pendências**. Teste: uma conversa que nunca viu esta consegue seguir só com isso.
3. Parar e avisar o autor, terminando a resposta assim (com o caminho real):

   > Etapa concluída e contexto salvo. Abra um chat novo: digite `/clear` e cole:
   > `/ai-task Leia <pasta>/CONTEXTO-SESSAO.md e continue de onde parou.`

- **Dentro do bloco, continuar** na mesma conversa. A cada decisão ou resultado importante, gravar na hora, para uma interrupção não perder nada.
- Pergunta do autor sobre o bloco que terminou → responder; a passagem continua valendo.
- Autor pede para seguir sem abrir chat novo → seguir, avisando uma vez que o contexto vai acumular.
- Correções da etapa 12 (inclusive a fatia curta de correção) ficam na conversa F.

## Leitura econômica
Tudo o que entra no contexto é relido em toda chamada seguinte.
- Referência da skill: ler só na etapa que a cita e só a seção usada (`grep -n` para achar, `sed -n 'a,bp'` para ler). Nunca `cat` de várias de uma vez.
- Código: `sed -n` no trecho, `grep -n ... | head -30`, `git show <ref>:<arquivo> | sed -n 'a,bp'`. Nada de `git show`/`cat` de arquivo inteiro nem `grep -r` sem limite.
- Arquivos da tarefa (relatório, planos): ler a seção que interessa, não o arquivo todo.
- Saída de teste/lint: só o resumo e as falhas (`| tail -30`).

## Fluxo

O checklist já vem no `CONTEXTO-SESSAO.md`; vá marcando:

```
- [ ] 0. Preparar: perfil · CLAUDE.md (skill init, se faltar) · fetch da base · branch a partir de origin/base · pasta
- [ ] 1. Investigar (só leitura; bug → laço vermelho) → relatorio-investigacao.md
- [ ] 2. Grilling (uma pergunta por vez) → decisões → spec.md → PORTÃO 1
- [ ] 3. Fatiar → plans/00-fatias.md → PORTÃO 2a
Para cada fatia (na ordem dos bloqueios):
- [ ] 4. atualizar-base.sh (merge de origin/base; conflito → resolver e testar antes de seguir)
- [ ] 5. Plano da fatia (Convenções + Testes primeiro) → PORTÃO 2b
- [ ] 6. RED → GREEN (skill tdd) → evidência no plano
- [ ] 7. Ver funcionando (skill run), se a fatia tem efeito visível
- [ ] 8. (sem agentes) conferir o diff da fatia contra o arquivo vizinho
- [ ] 9. Eixo Spec: diff × critérios de aceite → corrigir achados
- [ ] 10. Portões TDD + convenções (scripts) → reprovou? corrigir e repetir
- [ ] 11. Lint (sem erro novo) · atualizar-base.sh --checar = OK → PORTÃO 3 (revisão humana do diff) → commit (1 por repo por fatia) → hash no plano, 00-fatias e CONTEXTO
Depois de todas as fatias:
- [ ] 12. AVISAR o autor para rodar `/code-review low <branch da tarefa>` e esperar os achados → registrar no plano → corrigir achados (`simplify` só a pedido)
- [ ] 13. security-review (se tocou auth, permissões, entrada externa, banco, arquivos, segredos, dados pessoais)
- [ ] 14. PORTÃO 4 → atualizar-base.sh → testes → push / PR
- [ ] 14b. PR aberta: a cada retomada, atualizar-base.sh --checar → atrasou? atualizar, testes, push (com ok do autor)
```

### 0. Preparar
- Escolher o perfil (tabela acima).
- Perfil geral sem `CLAUDE.md` no repo → carregar a skill **`init`** e gerar: é ele que dá às etapas seguintes os comandos de teste/lint e as convenções. Anotar no `CONTEXTO-SESSAO.md`: branch base, comando de teste, de lint e como rodar o app.
- **Base atualizada** (`git fetch origin`), depois criar o branch da tarefa a partir de `origin/<base>` nos repos envolvidos (fast: `<TICKET>-<descricao>`; geral: perguntar o nome se o repo não tiver padrão visível). Ver [git-e-pr.md § Atualizar com o homolog](references/fastbuilt/git-e-pr.md#atualizar-com-o-homolog) no perfil fast.

### 1. Investigar
Só leitura. Tarefa grande → delegar a varredura ao agente `Explore`. Ler o glossário do perfil, se existir. Preencher `relatorio-investigacao.md` com **arquivo:linha**: funcionalidade parecida para copiar; validações de segurança (dado vindo de fora/app público); outros chamadores da função alterada (mudança *opt-in*); transação e ordem das escritas; bugs pré-existentes; **onde dá para testar** (arquivos de teste existentes, runner); e as **decisões em aberto**.

**Tarefa de bug** → ler `~/.agents/skills/diagnosing-bugs/SKILL.md` e seguir as fases 1–3 aqui: montar um **laço vermelho** (um comando, já rodado, que reproduz o sintoma exato do ticket, determinístico e rápido), minimizar o caso e listar 3–5 hipóteses falsificáveis para o autor antes de testá-las. Sem laço vermelho, não há hipótese: parar e pedir ao autor acesso, log ou dado que reproduza. O laço vira o RED da fatia da correção; a hipótese confirmada vai na mensagem do commit.

Pronto quando: toda seção do relatório está preenchida com `arquivo:linha` (ou "não se aplica"), "Onde testar" tem runner e arquivo, e cada dúvida de produto virou uma decisão em aberto.

### 2. Grilling e spec
Carregar a skill **`grilling`** e seguir [references/grilling.md](references/grilling.md): **uma pergunta por vez** (nunca rodadas), com opções e recomendação, só sobre decisões de produto. Junto, ler `~/.agents/skills/domain-modeling/SKILL.md` para afiar os termos: palavra vaga ou com dois sentidos ("usuário" = proprietário ou construtora?) vira pergunta, e o termo resolvido vai na hora para o glossário do perfil. ADR só se o autor pedir.

Pergunta que só se responde **vendo** (uma tela, um estado que muda) → protótipo descartável em `<tarefa>/prototipos/` (ler `~/.agents/skills/prototype/SKILL.md`; o protótipo fica na pasta da tarefa, não num branch do repo). A resposta volta para "Decisões tomadas".

Ao esvaziar a árvore, preencher "Decisões tomadas" no relatório e escrever a **`spec.md`** a partir do que já foi conversado, sem nova entrevista (modelo: [assets/spec.md](assets/spec.md)). Os **seams da tarefa** entram nela: preferir os que já existem, o mais alto possível, o menor número possível. Apresentar decisões + spec e **parar no PORTÃO 1**.

### 3. Fatiar
Seguir [references/fatias.md](references/fatias.md). Fatias **verticais**, **verificáveis sozinhas**, que cabem numa conversa, com bloqueios explícitos; de preferência a primeira é a "bala traçadora". Escrever `plans/00-fatias.md`, apresentar a lista e **parar no PORTÃO 2a** até o autor aprovar a granularidade e os bloqueios.

### 4–5. Plano da fatia
Antes do plano, `scripts/atualizar-base.sh <repos>`. Aviso de outra PR mexendo nos mesmos arquivos → citar no plano como risco de conflito e contar ao autor. Modelo: [assets/plano-fatia.md](assets/plano-fatia.md). A ordem das seções importa:
1. **Convenções** ([references/convencoes.md](references/convencoes.md)) — arquivo vizinho de cada camada (`arquivo:linha`), regras que se aplicam e, para cada arquivo **novo**, os candidatos examinados e o critério que justifica criar. Lições de review da base: `python3 "/home/usuario/Documentos/Dir/fast/A.I/base de conhecimento/scripts/buscar.py" <api|frontend> --arquivos <arquivos que a fatia altera> novo:<arquivos que cria> --card-arquivo <pasta da tarefa>/spec.md` (um repo por chamada; sem `spec.md`, `--card "<título e critérios do card>"`). Ler as lições "com gatilho" e "sempre" e levar os IDs que valem para "Regras que se aplicam" (as lições da base são `G*`, `A*`, `F*`, `R*`; os padrões do `padroes-*.md` usam outra numeração: citar como `padroes-api A1` para não confundir). Arquivo existente que a fatia vai alterar → também `scripts/licoes-prs.sh <repo> <arquivos>` e trazer o que os reviewers já cobraram nele (evitar antes de escrever é mais barato que corrigir na etapa 12).
2. **Testes primeiro** — seams (dos combinados na `spec.md`: o que pega e o que deixa passar) e casos, com o resultado esperado vindo da spec/decisões, nunca do código.
3. **Implementação** — passos curtos.

Em plan mode, apresentar com ExitPlanMode; senão, mostrar o resumo e **parar no PORTÃO 2b** ("sim, pode implementar"). Requisito mudou → **fork** `fatia-NNb-*.md` registrando a decisão revogada (e atualizar a `spec.md`).

### 6. RED → GREEN
Carregar a skill **`tdd`** e seguir [references/tdd.md](references/tdd.md) (+ [fastbuilt/tdd.md](references/fastbuilt/tdd.md) no perfil fast).
- **RED:** escrever só os testes da fatia, rodar e confirmar que **falham pelo motivo esperado** (ex. rota 404, texto não encontrado), não por erro de sintaxe/ambiente. Colar no plano o comando e a linha de resumo real do runner.
- **GREEN:** um teste por vez, só o código mínimo. Colar comando e resumo real. Teste alterado para "caber" no código só com o motivo registrado.

### 7. Ver funcionando
Se a fatia muda algo observável (tela, CLI, endpoint), carregar a skill **`run`** e confirmar no app real — teste passando não prova que a tela abre. Anotar o que foi visto em "Portões" do plano.

### 8. Conferência rápida
Sem agentes: o próprio modelo compara o diff da fatia com o arquivo vizinho (duplicação, código morto, nome fora do padrão), só nas linhas da fatia. A etapa 12 também é sem agentes; `code-review` e `simplify` só a pedido do autor, porque cada agente começa do zero e custa ~30–50k tokens só para abrir.

### 9. Eixo Spec
Comparar o diff com os critérios de aceite da fatia e a `spec.md`, citando a linha da spec em cada achado: (a) pedido que falta ou está pela metade; (b) comportamento que ninguém pediu; (c) pedido feito do jeito errado. Achado real → corrigir com teste que o reproduza; senão, registrar por que não procede. Os testes rodam uma vez, no passo 11, antes do commit.

### 10. Portões (a IA só aprova com evidência)
Os dois precisam aprovar antes do commit; o que fazer ao reprovar está em cada referência.

**TDD:** `scripts/portao-tdd.sh <plano>` + checklist de [references/tdd.md § Portão TDD](references/tdd.md#portão-tdd). APROVADO → anotar "TDD: APROVADO (<data>)" no plano.

**Convenções:** script e checklist manual de [references/convencoes.md § Portão](references/convencoes.md#portão-antes-do-commit-de-cada-fatia). APROVADO → anotar "Convenções: APROVADO (<data>)".

### 11. Lint e commit
Lint só conta erro **novo**. Depois, `scripts/atualizar-base.sh --checar <repos>`: atrasado → atualizar (sem `--checar`) e rodar os testes da fatia de novo antes de seguir. Então **PORTÃO 3**: mostrar ao autor o `git diff --stat`, o resumo dos testes, o status dos portões e a saída do `--checar`, junto com o **roteiro de revisão humana** abaixo. Esperar o ok. Commit com `git add <arquivos>` (testes e código da fatia juntos, em ambos os perfis), conventional commit em PT-BR no perfil fast (regras em `git-e-pr.md`) ou no padrão do `git log` no geral. Anotar o hash no plano, no `00-fatias.md` e no `CONTEXTO-SESSAO.md`.

**Roteiro de revisão humana** (o autor revisa o diff no `lazygit` e consulta o Claude; o objetivo é a entrega sair certa, não estudo, e o autor nunca precisa responder perguntas). Para cada arquivo do diff, em uma ou duas linhas:
- **O que mudou ou foi adicionado**, com `arquivo:linha` para ele achar no `lazygit`;
- **Por quê**: a decisão da spec ou o critério de aceite que pede, ou o arquivo vizinho que serviu de modelo;
- **Contexto geral**: onde entra no fluxo da tela ou do endpoint, quem mais chama o que mudou e o que pode ser afetado;
- **Pontos de atenção**: o que merece o olho dele (decisão sem resposta na spec, comportamento antigo alterado, risco de conflito).

Fechar com: "Revise no `lazygit` e me pergunte o que quiser sobre qualquer trecho." Pergunta do autor → responder com o trecho exato (`sed -n`) e o motivo; achado dele → corrigir antes do commit (com teste, se mudar comportamento) e mostrar de novo só o que mudou.

### 12. Revisão final e pré-review
**Perfil fast: parar e avisar o autor.** Escrever exatamente: "Todas as fatias estão prontas. Agora rode `/code-review low <branch da tarefa>` na pasta de cada repo com commit (repos: <repos>)." Não rodar a revisão por conta própria e não seguir para a etapa 13 antes dos achados. Um comando por repo com commit. A `/code-review` do Claude Code procura bugs no diff da branch e devolve a lista de achados. (Provisório: a `/code-review-fast` foi removida em 2026-12-11 e a nova versão, só de padronização, está sendo especificada.)

Com o relatório na conversa:
1. Registrar no plano da última fatia ("Revisão final") cada achado e o que será feito com ele.
2. **Corrigir** com bug confirmado → fatia curta de correção com teste. Ajuste de padrão aceito pelo autor → commit `style(...)` (com PORTÃO 3), depois de rodar os testes.
3. **Achado incerto** → levar ao autor.

**Perfil geral:** o autor não roda a `/code-review` aqui. O próprio modelo revisa, nesta conversa, lendo o diff uma vez (`git diff <primeiro-commit>^..HEAD -- <pastas>`): levanta hipóteses de bug por função alterada, confere cada uma só no trecho (`sed -n`), compara com o arquivo vizinho e com os smells de `~/.agents/skills/code-review/SKILL.md` § 3, e roda `scripts/licoes-prs.sh -a <login do gh auth status> <repo>`. Registrar no plano e tratar os achados como nos itens 1 e 2.

Fora da etapa 12 (perfil fast), `code-review` e `simplify` do Claude Code só se o autor pedir, porque cada uma abre agentes do zero (~31k tokens só para abrir, medido na PTF-1145). Nesse caso, `code-review` em nível `low` (`medium`/`high` só se o autor disser o nível), com o caminho do repo, o intervalo de commits e um resumo do que já foi conferido.

### 13. Segurança
Se a tarefa tocou autenticação, permissões, entrada vinda de fora, consultas a banco, arquivos, segredos ou dados pessoais, carregar a skill **`security-review`**. Achado real → nova fatia curta com teste.

### 14. Push e PR
Só com **PORTÃO 4** (pedido explícito do autor). `scripts/atualizar-base.sh <repos>`, rodar de novo todos os testes da tarefa (e os portões das fatias, se o merge mexeu nos mesmos arquivos). Perfil fast: [git-e-pr.md](references/fastbuilt/git-e-pr.md) — base `homolog`, título `[Homolog][<Módulo>] - [<TICKET>] ...`, label, link do Jira, PRs linkadas; no frontend, skill `frontend-pr-description`. Geral: template de PR do repo; sem template, o de `~/.agents/skills/pr/SKILL.md` (resumo visual, evidência antes/depois, porta de mão única ou dupla). No "Como testar"/"Evidências", citar os testes automáticos da tarefa com o RED e o GREEN.

## Padrões de código (perfil fast)
Aplicados em cada fatia (plano + portão) e de novo na pré-review. Seguir o **arquivo vizinho** mais recente e já revisado, e:
- Painel/App: [references/fastbuilt/padroes-frontend.md](references/fastbuilt/padroes-frontend.md)
- API: [references/fastbuilt/padroes-api.md](references/fastbuilt/padroes-api.md)
- Testes: [references/fastbuilt/padroes-testes.md](references/fastbuilt/padroes-testes.md)

## Manter vivo

- Ao fim de cada etapa/fatia, atualizar `plans/00-fatias.md` (status + commit) e o `CONTEXTO-SESSAO.md`: checklist, commits, pendências, ambiente e **próximo passo** concreto. É ele que permite outra conversa continuar sem reler tudo.
- Autor corrigiu o jeito de trabalhar ("não faça X", "sempre Y") → registrar em "Lições" no `CONTEXTO-SESSAO.md`; se valer para outras tarefas, propor a mudança nesta skill e só alterar com o ok do autor.
- Review novo na FastBuilt → propor a lição como candidata na base de conhecimento (`licoes/candidatas/`, formato no README dela) e a regra no `padroes-*.md` correspondente; gravar só com o ok do autor.

## Skills de base

Kit `github.com/mattpocock/skills`, instalado em `~/.agents/skills/` (versões em `~/.agents/.skill-lock.json`):
- Carregadas com a ferramenta Skill (cópias em `~/.claude/skills/`): `tdd`, `grilling`, `to-tickets`. A `to-tickets` só roda por comando do usuário; as regras dela estão em `references/fatias.md`.
- Lidas pelo arquivo, na etapa que as cita: `diagnosing-bugs` (1), `domain-modeling` e `prototype` (2), `code-review` § smells (12, a do kit; a do Claude Code só a pedido), `pr` (14). A `to-spec` virou o [assets/spec.md](assets/spec.md).
- `code-review`, `security-review`, `simplify`, `run` e `init` são as do Claude Code, não as do kit.
