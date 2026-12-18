# Grilling — uma pergunta por vez

Base: skill `grilling` (carregar com a ferramenta Skill para o método de mapear a árvore de decisões) e `~/.agents/skills/domain-modeling/SKILL.md` (afiar termos). Adaptação do autor: **uma pergunta por vez**, nunca rodadas com várias perguntas — o formato em rodadas da skill confundiu. Vale esta regra, não a da skill.

## Regras

1. Partir das **decisões em aberto** do `relatorio-investigacao.md` e mapear a árvore de decisões antes de começar.
2. Só perguntar o que **não depende** de outra decisão ainda aberta.
3. **Fato do código: descobrir lendo o código, nunca perguntar.** Só perguntar decisão de produto/regra. Fato que exige varredura → subagente; enquanto ele lê, seguir com as perguntas que não dependem dele.
4. **Termos:** palavra vaga, com dois sentidos ou que contradiz o glossário vira pergunta ("você diz 'cancelar' o chamado inteiro ou só o reembolso?"). Termo resolvido → glossário do perfil na hora. Conferir no código o que o autor afirma sobre o domínio; contradição vira pergunta.
5. A primeira pergunta costuma ser o **escopo** (o que entra agora, o que fica para depois).
6. Contexto pelo **ponto de vista de quem usa** (o que vê/clica/digita), sem código.
7. Sempre dar opções e uma **recomendação** com motivo (padrão do time, precedente no código), redigindo a pergunta para que "sim" aceite a recomendação.
8. Ao esvaziar a árvore: **tabela resumo** em "Decisões tomadas" do relatório → `spec.md` → **PORTÃO 1**: o autor confirma que o entendimento e a spec estão certos.

## Formato

```
❓ **Q3 - O que acontece se o reembolso já tiver chamado?**
Hoje o proprietário pode abrir o formulário pelo card e, antes de enviar, a construtora
associa outro chamado no painel. Quando ele clicar em "Enviar"...

A) Mostra erro e não cria o chamado
B) Cria o chamado, mas não vincula

➡️ Minha recomendação: A — não deixa chamado "solto"; é a mesma regra do vínculo manual.
```

## Resumo final

```
| # | Decisão | Escolha | Motivo |
|---|---|---|---|
| Q1 | ... | ... | ... |
```

Depois do resumo: escrever a `spec.md` (modelo `assets/spec.md`), apresentar e parar no PORTÃO 1. Depois dele: fatiar (`fatias.md`).
