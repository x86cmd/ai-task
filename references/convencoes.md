# Convenções em cada fatia

As convenções vêm do **arquivo vizinho** (o código mais recente e já revisado que faz algo parecido), do `CLAUDE.md` do repo e dos linters. No perfil fast há ainda as regras escritas do time (F*/A*/T* e lições de review): ver `fastbuilt/convencoes.md`. Este arquivo diz **quando** e **como** aplicá-las: em **toda fatia**, no plano (antes de aprovar) e no portão (antes do commit). A pré-review no fim da tarefa é a segunda checagem, não a primeira.

## No plano da fatia (seção "Convenções")

Preencher antes de pedir o "sim, pode implementar":

1. **Arquivo vizinho** de cada camada tocada, com `arquivo:linha`. É o molde: nomes, estrutura, tratamento de erro, testes.
2. **Regras que se aplicam** — só as relevantes para o que a fatia faz.
3. **Arquivos novos** — tabela com cada arquivo que a fatia **cria**, os candidatos existentes examinados e a justificativa (critérios abaixo). Se não cria nenhum: `Arquivos novos: nenhum`.

## Criar arquivo novo ou usar um existente?

Decidir pelo código, nesta ordem:

1. **Procurar o dono.** Buscar quem já cuida do mesmo **recurso/entidade** ou do mesmo **usuário/contexto** (`grep` pelo nome do domínio, pela rota parecida, pelo model envolvido). Anotar os candidatos com `arquivo:linha`.
2. **Usar o existente quando:** a ação é sobre uma entidade que já tem dono (controller, módulo, serviço); existe endpoint/função do mesmo contexto; o teste é do mesmo domínio (vai no arquivo de teste desse domínio); o cliente de um recurso já existe (método novo nele).
3. **Criar novo quando** (registrar qual critério valeu):
   - **sistema externo novo** sem cliente no projeto → um arquivo de serviço por sistema externo;
   - **recurso/entidade nova** sem nenhum dono — enfiar no arquivo de outro domínio misturaria responsabilidades;
   - o candidato é de **outro módulo** e ficaria incoerente;
   - **componente com ciclo de vida próprio** (script de terceiro, efeito, limpeza) ou usado em mais de um lugar;
   - teste de apoio do TDD que fica na pasta da tarefa **não conta aqui** (não entra no repo).
4. **Na dúvida** (dois critérios em conflito), apresentar ao autor as duas opções com a recomendação, como no grilling.

## Portão (antes do commit de cada fatia)

1. Rodar o script (repos tocados pela fatia):
   - perfil fast: `PERFIL=fast BASE=HEAD /home/usuario/.claude/skills/ai-task/scripts/portao-convencoes.sh <plano> <pastas>`, em toda fatia, antes do commit;
   - geral: `BASE=HEAD /home/usuario/.claude/skills/ai-task/scripts/portao-convencoes.sh <plano> <pasta>`.
   - Da 2ª fatia em diante: `BASE=HEAD` (antes do commit), senão os arquivos das fatias anteriores reprovam por engano.

   Ele confere a seção "Convenções" (preenchida e antes de "Testes primeiro"), a justificativa de cada arquivo novo e reprova **arquivo criado no diff que não está na tabela**. No perfil fast, confere também as regras de código do time nas linhas adicionadas.
2. Conferir à mão, comparando o diff com o arquivo vizinho:
   - [ ] **toda linha do diff é necessária para o objetivo da fatia** — nada de correção de lint/estilo/bug antigo em linha que a tarefa não precisava tocar (`git diff <base> -- <arquivo>` linha a linha)
   - [ ] sem comentário desnecessário, `const` usada uma vez, helper desnecessário
   - [ ] tratamento de erro e permissões no padrão do vizinho
   - [ ] nomes e idioma (código/mensagens) como no vizinho
   - [ ] perfil fast: checklist de `fastbuilt/convencoes.md`
3. **REPROVADO** → corrigir e rodar de novo (os testes da fatia têm de continuar passando). Três reprovações seguidas → parar e explicar ao autor.
