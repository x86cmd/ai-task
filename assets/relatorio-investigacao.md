# <TICKET> — <Título>

> Relatório de investigação (somente leitura — **nenhum código foi alterado**).
> Data: <AAAA-MM-DD> · Branch: `<branch>` · Repo(s): `<REPO>`

## 1. Requisitos (spec recebida)
<pedido/ticket organizado por ação/tela; marcar ⚠️ o que foi citado mas não fornecido (fluxos, protótipos)>

## 2. Visão geral da solução
<diagrama ASCII das camadas envolvidas>

**Infraestrutura já existente reaproveitável:** <funcionalidades parecidas para copiar>
**Migrations:** <nenhuma / quais>

## 3..N. Uma seção por ação/camada
- Onde está hoje (arquivo:linha)
- Padrão vizinho a copiar
- Como implementar
- ⚠️ Atenção

## Onde testar
| Camada | Seam | Runner / comando | Arquivo |
|---|---|---|---|

## Mapa de arquivos a alterar
| Camada | Arquivo | Alteração |
|---|---|---|

## Pontos de atenção / riscos
1. Dados vindos de fora (app público, requisição externa): validar dono/empresa/estado
2. Outros chamadores da função alterada (mudança opt-in)
3. Atomicidade / ordem das escritas
4. ...

## Bugs pré-existentes encontrados
- <arquivo:linha — descrição; só registrar, não corrigir de carona>

## Decisões em aberto (alimentam o grilling)
1. ...

## Decisões tomadas (resultado do grilling)
| # | Decisão | Escolha | Motivo |
|---|---|---|---|

Confirmado pelo autor (PORTÃO 1) em: <pendente>

## Referência rápida de código
| Item | Local |
|---|---|
