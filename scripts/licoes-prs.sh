#!/usr/bin/env bash
# Traz os comentários de review das PRs antigas que mexeram nos mesmos arquivos da tarefa,
# para a revisão conferir se o diff atual repete algum deles.
# Uso:
#   licoes-prs.sh [-n <PRs por arquivo>] [-a <login>] [-v] <repo> [<arquivo>...]
#   Sem arquivos: usa os do diff da tarefa (git diff --name-only origin/<BASE>...HEAD).
#   -n: quantas PRs mergeadas mais recentes olhar por arquivo (padrão 5; total máximo 20).
#   -a: também olha as últimas 10 PRs mergeadas desse autor e mostra todos os comentários delas,
#       de qualquer arquivo (são os pontos que ele costuma receber).
#   -v: comentário inteiro (por padrão, corta em 300 caracteres para não encher o contexto da IA).
# BASE=homolog por padrão. Cache das PRs mergeadas em ~/.cache/ai-task/prs/ (PR fechada não muda).
# Saída: 0 = listou (ou não há comentário) · 2 = erro.
set -uo pipefail

base="${BASE:-homolog}"
por_arquivo=5
autor=""
verboso=0
while [ $# -gt 0 ]; do
    case "$1" in
        -n) por_arquivo="$2"; shift 2 ;;
        -a) autor="$2"; shift 2 ;;
        -v) verboso=1; shift ;;
        -*) echo "Opção desconhecida: $1" >&2; exit 2 ;;
        *) break ;;
    esac
done
repo="${1:-}"
[ -n "$repo" ] || { echo "Uso: $0 [-n N] [-a <login>] [-v] <repo> [<arquivo>...]" >&2; exit 2; }
shift
g() { git -C "$repo" "$@"; }
g rev-parse --git-dir >/dev/null 2>&1 || { echo "Não é um repo git: $repo" >&2; exit 2; }

slug=$(g remote get-url origin | sed -E 's#(\.git)?$##; s#.*[:/]([^/]+/[^/]+)$#\1#')
owner="${slug%/*}"; name="${slug#*/}"

if [ $# -gt 0 ]; then
    arquivos=("$@")
else
    mapfile -t arquivos < <(g diff --name-only "origin/$base...HEAD")
fi
[ "${#arquivos[@]}" -gt 0 ] || { echo "Nenhum arquivo no diff contra origin/$base."; exit 0; }

# PRs mergeadas na base que mexeram em cada arquivo (merge commits "Merge pull request #N from ...").
# Merges de master/homolog (sincronização de release) não são PR de tarefa e ficam de fora.
declare -A prs=()
for f in "${arquivos[@]}"; do
    while read -r n; do
        [ -n "$n" ] && prs[$n]=1
    done < <(g log "origin/$base" --first-parent --merges --format=%s -- "$f" \
        | grep -vE "from [^ ]+/(master|homolog)$" \
        | grep -oE 'Merge pull request #[0-9]+' | grep -oE '[0-9]+' | head -n "$por_arquivo")
done
declare -A do_autor=()
if [ -n "$autor" ]; then
    while read -r n; do
        [ -n "$n" ] && prs[$n]=1 && do_autor[$n]=1
    done < <(cd "$repo" && gh pr list --author "$autor" --state merged -L 10 --json number --jq '.[].number')
fi
[ "${#prs[@]}" -gt 0 ] || { echo "Nenhuma PR antiga encontrada para esses arquivos."; exit 0; }
mapfile -t lista < <(printf '%s\n' "${!prs[@]}" | sort -rn | head -20)

cache="${XDG_CACHE_HOME:-$HOME/.cache}/ai-task/prs"
mkdir -p "$cache"

# Uma chamada GraphQL por PR: revisões gerais + primeiro comentário de cada thread de linha.
# Fica de fora: bot, comentário do próprio autor da PR, revisão sem texto.
query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){
  author{login}
  reviews(first:50){nodes{author{__typename login} state body}}
  reviewThreads(first:100){nodes{isResolved comments(first:1){nodes{author{__typename login} path line originalLine body}}}}}}}'
jqf='.data.repository.pullRequest as $p | ($p.author.login // "") as $dono
  | ($p.reviews.nodes[] | select(.author.__typename != "Bot" and .author.login != $dono and (.body | length) > 0)
      | ["geral", .author.login, .state, "", "", .body])
  , ($p.reviewThreads.nodes[] | .isResolved as $res | .comments.nodes[0]
      | select(. != null and .author.__typename != "Bot" and .author.login != $dono)
      | ["linha", .author.login, (if $res then "resolvido" else "aberto" end), .path, ((.line // .originalLine // "") | tostring), .body])
  | map(gsub("[\r\n\t]+"; " ")) | @tsv'

limite=300
[ "$verboso" = 1 ] && limite=100000
declare -A da_tarefa=()
for f in "${arquivos[@]}"; do da_tarefa[$f]=1; done

total=0
for n in "${lista[@]}"; do
    arq="$cache/$owner-$name-$n.tsv"
    if [ ! -s "$arq" ]; then
        gh api graphql -f query="$query" -F o="$owner" -F r="$name" -F n="$n" --jq "$jqf" > "$arq.tmp" 2>/dev/null \
            && mv "$arq.tmp" "$arq" || { rm -f "$arq.tmp"; echo "#$n: falha ao buscar (gh auth status?)" >&2; continue; }
        [ -s "$arq" ] || echo "-" > "$arq"   # PR sem comentário: cache vazio marcado
    fi
    todos=0; [ -n "${do_autor[$n]:-}" ] && todos=1
    saida=$(awk -F'\t' -v lim="$limite" -v todos="$todos" -v lst="$(printf '%s\n' "${!da_tarefa[@]}")" '
        BEGIN { split(lst, a, "\n"); for (i in a) tarefa[a[i]] = 1 }
        NF < 6 { next }
        { corpo = length($6) > lim ? substr($6, 1, lim) "…" : $6 }
        $1 == "geral" { print "  [geral] " $2 " (" $3 "): " corpo; next }
        ($4 in tarefa) || todos { print "  " $4 ($5 != "" ? ":" $5 : "") " — " $2 " (" $3 "): " corpo; next }
        { outros++ }
        END { if (outros) print "  (+" outros " comentário(s) em arquivos fora desta tarefa)" }
    ' "$arq")
    [ -z "$saida" ] && continue
    [ "$todos" = 1 ] && echo "== PR #$n (do autor)" || echo "== PR #$n"
    echo "$saida"
    total=$((total + 1))
done
[ "$total" -gt 0 ] || echo "PRs olhadas (${lista[*]}) sem comentário de review que se aplique."
exit 0
