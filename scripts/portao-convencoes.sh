#!/usr/bin/env bash
# Portão de convenções: confere a seção "Convenções" do plano e os arquivos novos em relação à base.
# Uso: [PERFIL=fast] [BASE=<ref>] portao-convencoes.sh <plans/fatia-NN-slug.md> <repo> [<repo>...]
# PERFIL=fast liga as regras de código da FastBuilt (F/A/T) e usa BASE=HEAD por padrão: roda antes do
# commit, sobre o que a fatia mudou. Depois de resolver conflito de merge, BASE=origin/homolog.
# Sem perfil, BASE é obrigatória (ex. BASE=HEAD).
# Saída 0 = APROVADO, 1 = REPROVADO.
set -uo pipefail

plan="${1:?Uso: portao-convencoes.sh <plans/fatia-NN-slug.md> <repo> [<repo>...]}"
shift
[ "$#" -gt 0 ] || { echo "Informe ao menos um repo (ex. .../src/api .../src/frontend)."; exit 1; }
[ -f "$plan" ] || { echo "REPROVADO: plano não encontrado: $plan"; exit 1; }
perfil="${PERFIL:-}"
if [ "$perfil" = fast ]; then
    base="${BASE:-HEAD}"
else
    base="${BASE:?Informe BASE=<branch base ou HEAD> (ou PERFIL=fast para homolog)}"
fi

problems=()
warnings=()

line_of() { grep -n -m1 -E "$1" "$plan" | cut -d: -f1; }

section() {
    awk -v pat="$1" -v lvl="$2" '
        $0 ~ pat { inside = 1; next }
        inside && match($0, /^#+ /) && RLENGTH - 1 <= lvl { exit }
        inside { print }
    ' "$plan"
}

field() {
    printf '%s\n' "$1" | awk -v p="- $2:" '
        found && /^[[:space:]]+[^[:space:]]/ { sub(/^[[:space:]]*(- )?/, ""); v = v (v == "" ? "" : " ") $0; next }
        found { exit }
        index($0, p) == 1 { found = 1; v = substr($0, length(p) + 1); sub(/^[[:space:]]*/, "", v) }
        END { if (found) print v }'
}

is_blank() { [ -z "${1//[[:space:]]/}" ] || printf '%s' "$1" | grep -qE '^[[:space:]]*<[^>]*>([[:space:]]*\((falhando|passando)\))?[[:space:]]*$'; }

conv_line=$(line_of '^## Convenções')
tests_line=$(line_of '^## Testes primeiro')
if [ -z "$conv_line" ]; then
    problems+=("Falta a seção '## Convenções' no plano.")
elif [ -n "$tests_line" ] && [ "$conv_line" -gt "$tests_line" ]; then
    problems+=("'## Convenções' precisa vir antes de '## Testes primeiro'.")
fi

conv=$(section '^## Convenções' 2)
is_blank "$(field "$conv" 'Arquivo vizinho')" && problems+=("Convenções: falta o arquivo vizinho (arquivo:linha).")
is_blank "$(field "$conv" 'Regras que se aplicam')" && problems+=("Convenções: falta a lista de regras que se aplicam.")

new_files_none=$(printf '%s\n' "$conv" | grep -ciE '^- Arquivos novos:[[:space:]]*nenhum' || true)
new_rows=$(printf '%s\n' "$conv" | grep -E '^\| *`[^`]+`' || true)
declared=()
if [ "$new_files_none" -eq 0 ]; then
    if [ -z "$new_rows" ]; then
        problems+=("Convenções: listar os arquivos novos na tabela ou escrever 'Arquivos novos: nenhum'.")
    else
        while IFS= read -r row; do
            file=$(printf '%s' "$row" | sed -E 's/^\| *`([^`]+)`.*/\1/')
            declared+=("$file")
            justification=$(printf '%s' "$row" | awk -F'|' '{ print $(NF-1) }')
            is_blank "$justification" && problems+=("Arquivo novo sem justificativa: $file")
        done <<< "$new_rows"
    fi
fi

is_declared() {
    local f="$1" d
    for d in "${declared[@]+"${declared[@]}"}"; do
        case "$f" in *"$d") return 0 ;; esac
        [ "$name/$f" = "$d" ] && return 0
    done
    return 1
}

# Linhas adicionadas: "arquivo:linha:conteúdo"
added_lines() {
    local repo="$1"
    git -C "$repo" diff -U0 "$base" -- . ':(exclude).github/pr-descriptions' 2>/dev/null | awk '
        /^\+\+\+ b\// { file = substr($0, 7); next }
        /^@@/ { split($3, a, ","); line = substr(a[1], 2) + 0; next }
        /^\+/ && !/^\+\+\+/ { print file ":" line ":" substr($0, 2); line++ }
    '
    git -C "$repo" ls-files --others --exclude-standard -- . ':(exclude).github/pr-descriptions' 2>/dev/null | while IFS= read -r f; do
        awk -v file="$f" '{ print file ":" NR ":" $0 }' "$repo/$f"
    done
}

new_files() {
    local repo="$1"
    git -C "$repo" diff --name-only --diff-filter=A "$base" -- . ':(exclude).github/pr-descriptions' 2>/dev/null
    git -C "$repo" ls-files --others --exclude-standard -- . ':(exclude).github/pr-descriptions' 2>/dev/null
}

for repo in "$@"; do
    git -C "$repo" rev-parse --verify -q "$base" >/dev/null || { problems+=("$repo: branch base '$base' não encontrado."); continue; }
    name=$(basename "$repo")

    while IFS= read -r f; do
        [ -z "$f" ] && continue
        is_declared "$f" || problems+=("$name/$f: arquivo novo fora da tabela 'Arquivos novos' do plano.")
    done < <(new_files "$repo" | sort -u)

    [ "$perfil" = fast ] || continue
    while IFS= read -r entry; do
        file=${entry%%:*}; rest=${entry#*:}; line=${rest%%:*}; code=${rest#*:}
        where="$name/$file:$line"
        case "$file" in
            *.js|*.jsx|*.ts|*.tsx) ;;
            *) continue ;;
        esac
        is_front=0; case "$file" in painel/*|app/*|designSystem/*) is_front=1 ;; esac
        is_test=0; case "$file" in *.test.js|*.spec.ts|*.spec.js) is_test=1 ;; esac

        if [ "$is_front" -eq 1 ]; then
            printf '%s' "$code" | grep -qE "from ['\"]styled-components['\"]" && problems+=("$where: styled-components (F1).")
            printf '%s' "$code" | grep -qE 'className=.*style=\{|style=\{.*className=' && problems+=("$where: className e style no mesmo elemento (F3).")
            printf '%s' "$code" | grep -qE '^[[:space:]]*export default' && problems+=("$where: export default (F5).")
        fi
        printf '%s' "$code" | grep -qE 'console\.(log|error)\(' && problems+=("$where: console.log/console.error (F7).")
        [ "$is_test" -eq 1 ] && printf '%s' "$code" | grep -qE '^[[:space:]]*it\(' && problems+=("$where: it( em vez de test( (T2).")
        printf '%s' "$code" | grep -qE 'sequelize\.query\(|Sequelize\.literal\(' && warnings+=("$where: SQL cru (A11) — justificar no plano se for mesmo necessário.")
    done < <(added_lines "$repo")
done

for w in "${warnings[@]+"${warnings[@]}"}"; do echo "AVISO: $w"; done

if [ "${#problems[@]}" -eq 0 ]; then
    echo "APROVADO: $plan"
    echo "Agora conferir o checklist manual de references/convencoes.md § Portão (e references/fastbuilt/convencoes.md no perfil fast)."
    exit 0
fi

echo "REPROVADO: $plan"
for p in "${problems[@]}"; do echo "  - $p"; done
exit 1
