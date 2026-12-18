#!/usr/bin/env bash
# Garante que o branch da tarefa contém a última versão da base (origin/<BASE>), sem trocar de branch.
# Uso:
#   atualizar-base.sh -b <branch> <repo>...        # fetch + merge de origin/<BASE>; o branch tem de estar em checkout na pasta
#   atualizar-base.sh --checar [-b <branch>] <repo>...  # só verifica (não altera nada além do fetch); sai 1 se atrasado
#   -v: listas completas (por padrão, 5 itens + "(+N)", para não encher o contexto da IA)
# BASE=homolog por padrão. Saída: 0 = em dia · 1 = atrasado (--checar) · 2 = conflito/erro (parar e resolver).
set -uo pipefail

base="${BASE:-homolog}"
checar=0
verboso=0
branch_arg=""
while [ $# -gt 0 ]; do
    case "$1" in
        --checar) checar=1; shift ;;
        -v) verboso=1; shift ;;
        -b) branch_arg="$2"; shift 2 ;;
        -*) echo "Opção desconhecida: $1" >&2; exit 2 ;;
        *) break ;;
    esac
done
if [ $# -eq 0 ]; then
    echo "Uso: $0 [--checar] [-v] [-b <branch>] <repo>..." >&2
    exit 2
fi

# Lista indentada; sem -v, corta em 5 itens.
lista() {
    if [ "$verboso" = 1 ]; then sed 's/^/          /'
    else awk 'NR<=5 {print "          " $0} END {if (NR>5) print "          (+" NR-5 "; -v para ver todos)"}'
    fi
}

status=0
for repo in "$@"; do
    echo "== $(basename "$(cd "$repo" && pwd)")"
    g() { git -C "$repo" "$@"; }

    if [ "$checar" = 0 ] && [ -z "$branch_arg" ]; then
        echo "  ERRO: para fazer o merge, informe -b <branch-da-tarefa>."; status=2; continue
    fi
    branch="${branch_arg:-$(g branch --show-current)}"
    if [ -z "$branch" ] || [ "$branch" = "$base" ]; then
        echo "  ERRO: branch da tarefa não identificado (atual: '${branch:-detached}'). Use -b <branch> ou faça checkout dele."
        status=2; continue
    fi
    if ! g rev-parse --verify -q "$branch^{commit}" >/dev/null; then
        echo "  ERRO: o branch '$branch' não existe neste repo."; status=2; continue
    fi
    if [ "$checar" = 0 ] && [ "$branch" != "$(g branch --show-current)" ]; then
        echo "  ERRO: '$branch' não está em checkout aqui. Para atualizar sem mexer no checkout atual:"
        echo "        git -C \"$repo\" worktree add \"<tarefa>/worktrees/$(basename "$repo")\" $branch"
        status=2; continue
    fi

    if ! g fetch -q origin 2>/dev/null && ! g -c credential.helper='!gh auth git-credential' fetch -q origin; then
        echo "  ERRO: fetch falhou (conta do gh? ver git-e-pr.md)"; status=2; continue
    fi

    if ! g rev-parse --verify -q "origin/$base^{commit}" >/dev/null; then
        echo "  ERRO: origin/$base não existe (informe BASE=<branch>)."; status=2; continue
    fi

    atras=$(g rev-list --count "$branch..origin/$base")
    frente=$(g rev-list --count "origin/$base..$branch")
    echo "  $branch: $frente à frente, $atras atrás de origin/$base ($(g rev-parse --short "origin/$base"))"

    # Outras PRs abertas que mexem nos mesmos arquivos: aviso antecipado de conflito.
    meus=$(g diff --name-only "origin/$base...$branch")
    if [ -n "$meus" ] && command -v gh >/dev/null; then
        (cd "$repo" && gh pr list --base "$base" --state open --limit 100 --json number,title,headRefName,author,files \
            --jq ".[] | select(.headRefName != \"$branch\") | \"\(.number)\t\(.author.login)\t\(.title)\t\([.files[].path] | join(\" \"))\"" 2>/dev/null) |
        while IFS=$'\t' read -r num autor titulo arquivos; do
            comuns=$(comm -12 <(printf '%s\n' "$meus" | sort) <(tr ' ' '\n' <<<"$arquivos" | sort))
            [ -n "$comuns" ] && echo "  AVISO: PR #$num ($autor) \"$titulo\" mexe nos mesmos arquivos:" && lista <<<"$comuns"
        done
    fi

    pendentes=""
    [ "$(g branch --show-current)" = "$branch" ] && pendentes=$(g diff --name-only --diff-filter=U)
    if [ -n "$pendentes" ]; then
        echo "  ERRO: há conflito não resolvido; resolver antes de seguir:"; lista <<<"$pendentes"
        status=2; continue
    fi

    if [ "$atras" = 0 ]; then
        echo "  OK: em dia com origin/$base"
    elif [ "$checar" = 1 ]; then
        conflitos=$(g merge-tree --write-tree --name-only "$branch" "origin/$base" 2>/dev/null | sed -n '2,/^$/p' | sed '/^$/d')
        if [ -n "$conflitos" ]; then
            echo "  ATRASADO e o merge vai dar CONFLITO em:"; lista <<<"$conflitos"
        else
            echo "  ATRASADO (merge sem conflito). Rode sem --checar para atualizar."
        fi
        [ "$status" = 0 ] && status=1
    else
        # --autostash guarda a mudança ainda não commitada e a devolve depois do merge.
        if g merge --autostash --no-edit "origin/$base" >/dev/null 2>&1; then
            if [ -n "$(g diff --name-only --diff-filter=U)" ]; then
                echo "  CONFLITO ao devolver a mudança não commitada (ela também segue guardada em 'git stash list'). Resolver:"
                g diff --name-only --diff-filter=U | lista
                status=2; continue
            fi
            echo "  ATUALIZADO: merge de origin/$base feito ($(g rev-parse --short HEAD)). Rodar os testes da tarefa de novo."
        elif g rev-parse -q --verify MERGE_HEAD >/dev/null; then
            echo "  CONFLITO no merge (em andamento, não abortado). Resolver mantendo a intenção dos dois lados e commitar; a mudança não commitada volta depois do commit:"
            g diff --name-only --diff-filter=U | lista
            status=2; continue
        else
            echo "  ERRO: o git recusou o merge (arquivo novo no caminho ou mudança incompatível). Rodar o merge à mão para ver a mensagem."
            status=2; continue
        fi
    fi

    pr=$(cd "$repo" && gh pr view "$branch" --json number,mergeable,state --jq 'select(.state=="OPEN") | "#\(.number) \(.mergeable)"' 2>/dev/null)
    [ -n "$pr" ] && echo "  PR aberta: $pr"
done
exit $status
