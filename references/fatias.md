# Fatias — metodologia de pequenas entregas

Adaptado da skill `to-tickets` (Matt Pocock, `github.com/mattpocock/skills`; cópia em `~/.claude/skills/to-tickets/`, igual à do kit em `~/.agents/skills/`): em vez de publicar tickets num tracker, cada fatia vira um arquivo em `plans/` da pasta da tarefa.

## O que é uma fatia

Uma **fatia** é um caminho **estreito mas completo** por todas as camadas que a funcionalidade precisa (ex. API, telas, testes). Ela é **vertical**, não horizontal:

| Vertical (certo) | Horizontal (errado) |
|---|---|
| "Aba nova aparece e carrega o chat" (painel + teste e2e) | "Fazer toda a API" |
| "Usuário chega identificado no chat" (API + painel + testes) | "Fazer todas as telas" |
| "Logout limpa a conversa" (painel + teste) | "Escrever todos os testes" |

Regras:
- **Verificável sozinha:** ao terminar, dá para mostrar funcionando (na tela ou pelos testes automáticos).
- **Cabe numa conversa:** se o plano da fatia passa de ~1 tela de "Implementação", dividir.
- **Bala traçadora:** de preferência a fatia 01 é o caminho mais fino de ponta a ponta, que valida a arquitetura antes de engordar.
- **Prefactor primeiro:** se uma mudança preparatória deixa o resto fácil ("make the change easy, then make the easy change"), ela é a fatia 01.
- **Bloqueios explícitos:** cada fatia diz quais fatias precisam estar prontas antes dela. Sem bloqueio = pode começar já.
- **Um commit por repo por fatia.** Uma fatia que só toca um repo tem um commit só.

### Exceção: refactor largo

Uma mudança mecânica que quebra muitos lugares de uma vez (renomear coluna, trocar tipo compartilhado) não cabe numa fatia vertical. Usar **expandir → migrar → contrair**:
1. **Expandir:** adicionar a forma nova ao lado da antiga (nada quebra).
2. **Migrar** os chamadores em lotes (por pasta/módulo), cada lote uma fatia bloqueada pela expansão.
3. **Contrair:** remover a forma antiga quando ninguém mais usa, numa fatia bloqueada por todos os lotes.

## Como fatiar

1. Partir da `spec.md` (histórias de usuário e seams) e do `relatorio-investigacao.md` (PORTÃO 1 já aprovado). Toda história da spec cai em alguma fatia ou no "Fora do escopo".
2. Rascunhar as fatias e escrever `plans/00-fatias.md` (modelo: `assets/fatias.md`).
3. **Apresentar ao autor** como lista numerada. Para cada fatia: **título**, **bloqueada por**, **o que entrega** (do ponto de vista de quem usa a tela).
4. Perguntar:
   - A granularidade está boa (grossa demais / fina demais)?
   - Os bloqueios estão certos (cada fatia só depende do que realmente a impede)?
   - Alguma fatia deve ser juntada ou dividida?
5. Repetir até o autor aprovar (PORTÃO 2a), numerando na ordem dos bloqueios (quem bloqueia vem antes). Os planos `fatia-NN-<slug>.md` são escritos um a um, na etapa de planejamento.

## Ordem de execução

Trabalhar a **fronteira**: qualquer fatia cujos bloqueios estão todos prontos. Numa cadeia linear, de cima para baixo. Uma fatia por vez: plano aprovado → conversa nova → RED → GREEN → run → eixo Spec → portões → commit → conversa nova.

## No `00-fatias.md`

- Sem caminhos de arquivo nem código (ficam velhos rápido): isso vai no plano de cada fatia.
- Critérios de aceite da fatia em checklist, do ponto de vista do usuário.
- Status: `planejada` → `plano aprovado` → `RED` → `GREEN` → `portões aprovados` → `commitada (<hash>)`.
