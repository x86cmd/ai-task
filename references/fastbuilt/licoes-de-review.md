# Lições de code review

Mudou para a base de conhecimento da `/code-review-fast` (2026-12-09), que é a fonte única das lições de review:
`/home/usuario/Documentos/Dir/fast/A.I/base de conhecimento/` (README lá).

Para achar as lições de uma fatia:

```bash
python3 "/home/usuario/Documentos/Dir/fast/A.I/base de conhecimento/scripts/buscar.py" <api|frontend> \
  --arquivos <arquivos que a fatia altera> novo:<arquivos que cria> --card-arquivo <pasta da tarefa>/spec.md
```

O que estava aqui foi para lá: o domínio Reembolso virou `licoes/dominio/R1`–`R5` (achadas pelo card ou pelo código de reembolso),
e o feedback direto das PRs api#1263 e frontend#901 já estava coberto pelas lições gerais (G1, G4, G5, G18, A11, A13, F1, F3, F5).
O texto antigo está em `/home/usuario/Documentos/Dir/fast/A.I/backups/ai-task-2026-12-09.tar.gz`.
