#!/usr/bin/env bash
# Cria a pasta da tarefa, fora do repo, a partir dos modelos em assets/.
# Uso:
#   nova-tarefa.sh fast <TICKET> "<título>"            # FastBuilt → .../fast/A.I/cards e tarefas/<TICKET>
#   nova-tarefa.sh <caminho-do-repo> <slug> "<título>"  # qualquer repo → ~/Documentos/Dir/A.I/ai-task/<repo>/<slug>
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Uso: $0 fast <TICKET> \"<título>\"  |  $0 <caminho-do-repo> <slug> \"<título>\"" >&2
    exit 1
fi

skill_dir="$(cd "$(dirname "$0")/.." && pwd)"
id="$2"
title="${3:-<Título>}"
today="$(date +%F)"

if [ "$1" = fast ]; then
    perfil=fast
    repo="/home/usuario/Documentos/Dir/fast/repositorios fast/src (api, frontend)"
    dest="${FAST_TAREFAS_DIR:-/home/usuario/Documentos/Dir/fast/A.I/cards e tarefas}/$id"
else
    perfil=geral
    repo="$(cd "$1" && pwd)"
    dest="${AI_TASK_DIR:-$HOME/Documentos/Dir/A.I/ai-task}/$(basename "$repo")/$id"
fi

if [ -e "$dest/CONTEXTO-SESSAO.md" ]; then
    echo "Já existe: $dest — retome lendo $dest/CONTEXTO-SESSAO.md"
    exit 0
fi

mkdir -p "$dest/plans"
title=$(printf '%s' "$title" | sed -e 's/[\\&|]/\\&/g')
subst() {
    sed -e "s|<TICKET>|$id|g" -e "s|<AAAA-MM-DD>|$today|g" -e "s|<Título>|$title|g" \
        -e "s|<PASTA>|$dest|g" -e "s|<REPO>|$repo|g" -e "s|<PERFIL>|$perfil|g" "$1" > "$2"
}
subst "$skill_dir/assets/CONTEXTO-SESSAO.md" "$dest/CONTEXTO-SESSAO.md"
subst "$skill_dir/assets/relatorio-investigacao.md" "$dest/relatorio-investigacao.md"
subst "$skill_dir/assets/spec.md" "$dest/spec.md"
subst "$skill_dir/assets/fatias.md" "$dest/plans/00-fatias.md"

echo "Criado: $dest (perfil $perfil)"
find "$dest" -type f | sort
