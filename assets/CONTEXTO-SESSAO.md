# <TICKET> — <Título>

> **Como retomar numa conversa nova:** diga apenas
> `/fast-1-investigar <PASTA>/CONTEXTO-SESSAO.md`
>
> Perfil: **<PERFIL>** · Criada em: <AAAA-MM-DD> · Última atualização: <AAAA-MM-DD>

---

## 0. O que ler

**Este arquivo** e depois só a lista "Ler" do [Próximo passo](#4-próximo-passo). Fluxo e regras: skills `fast-1` a `fast-7`.

Onde está cada coisa (consultar, não ler tudo):
- [`spec.md`](./spec.md) — o que vai ser construído, seams, fora do escopo.
- [`relatorio-investigacao.md`](./relatorio-investigacao.md) — código (arquivo:linha), riscos, decisões.
- [`plans/00-fatias.md`](./plans/00-fatias.md) — mapa das fatias; um plano por fatia em [`plans/`](./plans/).
- Perfil fast: padrões e glossário do time em `~/.claude/skills/ai-task/references/fastbuilt/`.

---

## 1. Dados da tarefa

- Repo(s): `<REPO>`
- Ticket / link: <Jira, issue ou —>
- Branch base: <homolog / main / a descobrir> · Branch da tarefa: <a criar>
- Pasta de trabalho por repo: <caminho do repo ou da worktree>
- Último atualizar-base: <data> · origin/<base> em <hash>
- PRs: <ainda não abertas>

### Ambiente
- Testes: <comando>
- Lint: <comando>
- Rodar o app: <comando>
- <ajustes no banco local, dados de teste, dependências instaladas>

---

## 2. Checklist

- [ ] 0. Preparar: CLAUDE.md · fetch da base · branch a partir de origin/base · pasta
- [ ] 1. Investigar (bug → laço vermelho) → relatorio-investigacao.md
- [ ] 2. Grilling → decisões → spec.md → PORTÃO 1
- [ ] 3. Fatiar → plans/00-fatias.md → PORTÃO 2a
- [ ] (por fatia) atualizar-base.sh · plano → PORTÃO 2b · RED→GREEN · run · eixo Spec · portões TDD + convenções · lint · testes · atualizar-base.sh --checar · PORTÃO 3 · commit (chat novo entre as skills fast-*)
- [ ] Revisão final sem agentes: caça a bugs + pré-review + comentários de PRs antigas (licoes-prs.sh) no diff da tarefa (code-review/simplify só a pedido)
- [ ] Achados da revisão tratados ("Revisão final" do último plano)
- [ ] security-review (se aplicável)
- [ ] PORTÃO 4 → atualizar-base.sh · testes · push / PR
- [ ] PR aberta: a cada retomada, atualizar-base.sh --checar (MERGEABLE? em dia?)

---

## 3. Estado atual

### Commits (sem push)

| Repo | Commit | Fatia | O que fez |
|---|---|---|---|

### Fatias
- Ver [`plans/00-fatias.md`](./plans/00-fatias.md). Fatia atual: <NN — planejada / plano aprovado / RED / GREEN / portões aprovados / commitada>

### Comportamento entregue até aqui
1. <pelo ponto de vista de quem usa>

### Pendências / fora do escopo
- <problemas pré-existentes registrados, dúvidas para o PO, teste manual>

---

## 4. Próximo passo

- **Etapa:** 0–1, preparar e investigar. **Skill:** `/fast-1-investigar`.
- **Ler:** o ticket/pedido e o glossário do perfil.
- **Fazer:** investigar o código e preencher o relatório.
- **Pendências / decisões em aberto:** <lista>

---

## Lições
- <correções do autor sobre o jeito de trabalhar nesta tarefa>
