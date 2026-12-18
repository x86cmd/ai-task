# TDD em cada fatia

Base: skill `tdd` (Matt Pocock, `~/.claude/skills/tdd/`, com `tests.md` e `mocking.md`) — carregar com a ferramenta Skill antes do RED. Este arquivo adapta as regras dela e define o **portão** que aprova ou reprova a fatia. Perfil fast: seams, onde ficam os testes e o que mockar estão em `fastbuilt/tdd.md`.

## Ciclo

1. **Seams combinados.** Os seams da tarefa são decididos na `spec.md` (PORTÃO 1): os que já existem primeiro, o mais alto possível, o menor número possível. No plano da fatia, listar os que ela usa, com uma linha do que cada um pega e do que não pega. O autor aprova junto com o plano. Teste só em seam aprovado. Forma da interface em dúvida (onde fica o seam, quanto ela esconde) → vocabulário de `~/.agents/skills/codebase-design/SKILL.md`.
   - **Sem seam correto** (o único disponível é raso demais para reproduzir o comportamento como ele acontece de verdade) → isso é um achado: registrar no plano e avisar o autor, em vez de testar num seam que dá falsa confiança.
2. **Casos escritos no plano antes do código** (seção "Testes primeiro"), com o resultado esperado tirado da **spec/decisões** (texto literal, status HTTP, mensagem), nunca do código.
3. **RED:** escrever os testes da fatia → rodar → todos os novos **falham pelo motivo esperado**. Falhar por erro de import, sintaxe ou ambiente **não conta** como RED: corrigir o teste/ambiente e rodar de novo.
4. **GREEN:** um teste por vez, só o código mínimo para ele passar. Nada de funcionalidade "para depois".
5. **Refatorar** fica para a conferência rápida da fatia (passo 8, sem agentes) e para a revisão final da tarefa (passo 12); os testes rodam uma vez antes do commit.

> A skill `tdd` alerta contra "fatia horizontal" (escrever *todos* os testes da funcionalidade e depois *todo* o código). Aqui isso é evitado pelo tamanho: os testes escritos primeiro são só **os da fatia atual**, que é pequena. Na hora de fazer passar, ir **um teste por vez**.

## Onde ficam os testes

- Testes que fazem parte do projeto e rodam na CI (unitários/integração do domínio) → no arquivo de teste do domínio, **dentro do repo**, seguindo o vizinho. No perfil fast, o teste novo da tarefa também vai para o repo e para a PR, no lugar do vizinho (`fastbuilt/tdd.md`).
- Sondas e imagens de apoio só ao TDD da tarefa (não são testes do projeto) → **na pasta da tarefa** (`<pasta>/testes-e2e/`), nunca no repo.

## O que mockar

Só **fronteiras do sistema** (ver `~/.claude/skills/tdd/mocking.md`): API externa (mockar o nosso serviço que a chama), terceiros carregados na tela, relógio/aleatório. **Não** mockar controllers, models ou helpers nossos. Banco: o de teste, montado pelo código real.

## Anti-padrões (reprovam no portão)

- **Acoplado à implementação:** testa função privada, conta chamadas internas, confere direto no banco em vez de pela interface.
- **Tautológico:** o esperado é recalculado do mesmo jeito que o código calcula (passa por construção).
- **Ajustado ao código:** teste mudado depois do RED só para passar, sem motivo de spec registrado.
- **Sem RED de verdade:** o teste já passava antes do código (não testa nada novo).
  - Exceção: **teste de guarda** — protege um comportamento que já existe e que uma decisão manda manter. Ele passa no RED por desenho. Marcar o caso no plano com **(guarda — <decisão>)** e citar na evidência RED; cada fatia precisa de pelo menos um teste que falha de verdade.

## Evidência no plano

Copiar a **linha de resumo real** do runner, sem reescrever:

```
### Evidência RED
- Comando: `npm test -- src/controllers/hubspot/hubspot.test.js --forceExit`
- Resultado: `Tests: 4 failed, 4 total` (falhando)
- Motivo: rota inexistente → 404 / `createVisitorIdentificationToken is not a function`

### Evidência GREEN
- Comando: (o mesmo)
- Resultado: `Tests: 4 passed, 4 total` (passando)
- Testes alterados após o RED: não
```

## Portão TDD

Executar `scripts/portao-tdd.sh <plano-da-fatia.md>`. Ele confere no plano:
1. "Testes primeiro" existe e vem **antes** de "Implementação".
2. Há pelo menos um caso de teste e todos estão marcados `[x]` (escritos).
3. Evidência RED preenchida, com resultado "falhando" e motivo.
4. Evidência GREEN preenchida, com resultado "passando" e sem "falh".
5. "Testes alterados após o RED" = `não`, ou `sim` acompanhado de motivo.

E a IA confere, antes de dar APROVADO:
- [ ] Os arquivos de teste citados existem no diff da fatia (`git diff --name-only`) ou na pasta da tarefa.
- [ ] O resultado esperado de cada teste vem da spec/decisões (não é tautológico).
- [ ] Nada nosso foi mockado; só fronteiras.
- [ ] Rodar de novo o comando GREEN agora → continua passando.
- [ ] A suíte do arquivo inteiro (não só `-t`) passa, sem quebrar teste antigo.

**Reprovou →** corrigir e rodar o portão de novo. Se o código foi escrito antes do teste: guardar o código da fatia em `<tarefa>/testes-e2e/codigo.patch` (`git diff -- <arquivos>`; arquivo novo vai para a mesma pasta), desfazer com `git restore <arquivos>`, rodar o RED e reaplicar com `git apply`. Nunca `git stash`: ele é compartilhado entre worktrees. Três reprovações seguidas → parar e explicar o bloqueio ao autor.
