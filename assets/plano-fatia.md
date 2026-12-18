# <TICKET> · Fatia <NN> — <título pelo ponto de vista de quem usa>

> Contexto: [`../spec.md`](../spec.md) · [`../relatorio-investigacao.md`](../relatorio-investigacao.md) · Mapa: [`00-fatias.md`](./00-fatias.md) · Regras: [tdd.md](/home/usuario/.claude/skills/ai-task/references/tdd.md), [convencoes.md](/home/usuario/.claude/skills/ai-task/references/convencoes.md)
> Bloqueada por: <fatias / nenhuma> <!-- fork: "Fork de: ..." + decisão revogada -->
> Branch: `<branch>` (repos <...>)
> Status: **plano — aguardando "sim, pode implementar"** (depois: plano aprovado, PORTÃO 2b em <data>)
> Data: <AAAA-MM-DD>

## Objetivo
<o que passa a funcionar ao fim desta fatia; o que fica para a próxima>

## Critérios de aceite
- [ ] <do ponto de vista do usuário>

## Decisões que valem para esta fatia

| # | Decisão | Motivo |
|---|---|---|
| Q1 | | |

## Fatos do código
- <arquivo:linha — o que existe e será reaproveitado>

## Convenções
> Ver `references/convencoes.md` (e `references/fastbuilt/convencoes.md` no perfil fast). Preencher antes de pedir aprovação.

- Arquivo vizinho: <arquivo:linha por camada — o molde a copiar, inclusive para os testes>
- Regras que se aplicam: <perfil fast: IDs F*/A*/T* + lições de review; geral: regras do CLAUDE.md/linters que valem aqui>
- Arquivos novos: <"nenhum" ou a tabela abaixo>

| Arquivo | Candidatos existentes examinados | Critério | Justificativa |
|---|---|---|---|
| `<caminho/novo>` | <arquivo:linha — por que não serve> | <sistema externo novo / recurso novo / outro módulo / ciclo de vida próprio / spec nova> | <uma frase> |

## Testes primeiro

### Seams
| Seam | Pega | Não pega |
|---|---|---|
| <interface pública onde o teste observa o comportamento> | <...> | <...> |

### Casos (escritos e vistos falhando antes do código)
Arquivo: `<arquivo de teste>`
- [ ] `should <comportamento>` → esperado: <valor literal da spec/decisão>

### Evidência RED
- Comando: <comando>
- Resultado: <linha de resumo real do runner> (falhando)
- Motivo: <por que falha — ex. rota inexistente>

### Evidência GREEN
- Comando: <comando>
- Resultado: <linha de resumo real do runner> (passando)
- Testes alterados após o RED: <não / sim — motivo>

### Portões
- TDD: <APROVADO / REPROVADO (n) — data e o que foi corrigido>
- Convenções: <APROVADO / REPROVADO (n) — data e o que foi corrigido>
- Visto funcionando (run): <o que foi observado, ou "não se aplica">
- Conferência rápida (sem agentes): <o que mudou, ou "nada">
- Eixo Spec: <faltando / fora do pedido / feito errado — linha da spec e destino de cada um, ou "sem achados">
- Lint: <sem erro novo>
- Commit (PORTÃO 3): <data do ok do autor>

## Implementação (só depois do RED)

### <camada> — `<arquivo>`
1. ...

## Como testar (manual)
1. <passo pela tela/CLI>

## Dúvidas para o PO
- ...

## Commits previstos
- `<repo>`: `feat(<escopo>): ...`

## Notas da implementação
- <preencher depois: desvios do plano e por quê>

## Revisão final
<preenchida na revisão da tarefa, no plano de maior número>

| # | Achado | Destino | Commit |
|---|---|---|---|
