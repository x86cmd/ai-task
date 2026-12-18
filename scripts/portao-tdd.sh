#!/usr/bin/env bash
# Portão TDD: confere no plano da fatia se os testes vieram antes do código (RED → GREEN).
# Uso: portao-tdd.sh <plans/fatia-NN-slug.md>
# Saída 0 = APROVADO, 1 = REPROVADO (lista o que falta).
set -uo pipefail

plan="${1:?Uso: portao-tdd.sh <plans/fatia-NN-slug.md>}"
[ -f "$plan" ] || { echo "REPROVADO: plano não encontrado: $plan"; exit 1; }

problems=()

line_of() { grep -n -m1 -E "$1" "$plan" | cut -d: -f1; }

# Conteúdo de uma seção: da linha do título até o próximo título de nível igual ou maior.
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

tests_line=$(line_of '^## Testes primeiro')
impl_line=$(line_of '^## Implementação')

if [ -z "$tests_line" ]; then
    problems+=("Falta a seção '## Testes primeiro'.")
elif [ -n "$impl_line" ] && [ "$tests_line" -gt "$impl_line" ]; then
    problems+=("'## Testes primeiro' precisa vir antes de '## Implementação'.")
fi

cases=$(section '^### Casos' 3 | grep -E '^- \[[ xX]\] ' || true)
total=$(printf '%s' "$cases" | grep -c . || true)
pending=$(printf '%s' "$cases" | grep -c '^- \[ \]' || true)
if [ "$total" -eq 0 ]; then
    problems+=("Nenhum caso de teste listado em '### Casos'.")
elif [ "$pending" -gt 0 ]; then
    problems+=("$pending de $total casos ainda não marcados como escritos ([x]).")
fi

red=$(section '^### Evidência RED' 3)
red_cmd=$(field "$red" 'Comando')
red_res=$(field "$red" 'Resultado')
red_why=$(field "$red" 'Motivo')
is_blank "$red_cmd" && problems+=("Evidência RED sem comando.")
if is_blank "$red_res"; then
    problems+=("Evidência RED sem resultado.")
elif ! printf '%s' "${red_res//(falhando)/}" | grep -qiE '[1-9][0-9]* +(tests? +|testes? +)?(failed|failing|falh)|(fail|falh)[a-z]*:? +[1-9]'; then
    problems+=("Evidência RED não mostra testes falhando.")
fi
is_blank "$red_why" && problems+=("Evidência RED sem o motivo da falha.")

green=$(section '^### Evidência GREEN' 3)
green_cmd=$(field "$green" 'Comando')
green_res=$(field "$green" 'Resultado')
# há fatias com mais de um comando: todas as linhas de resultado contam
green_all=$(printf '%s\n' "$green" | grep -E '^- Resultado:' | sed 's/(falhando)//g')
changed=$(field "$green" 'Testes alterados após o RED')
is_blank "$green_cmd" && problems+=("Evidência GREEN sem comando.")
if is_blank "$green_res"; then
    problems+=("Evidência GREEN sem resultado.")
elif printf '%s' "$green_all" | grep -qiE '[1-9][0-9]* +(tests? +|testes? +)?(failed|failing|falh)|falhando'; then
    problems+=("Evidência GREEN ainda tem teste falhando.")
elif ! printf '%s' "$green_res" | grep -qiE 'pass'; then
    problems+=("Evidência GREEN não mostra testes passando.")
fi
if is_blank "$changed"; then
    problems+=("Responder 'Testes alterados após o RED' (não / sim — motivo).")
elif printf '%s' "$changed" | grep -qiE '^sim' && ! printf '%s' "$changed" | grep -qE '—|-|:'; then
    problems+=("Testes alterados após o RED sem motivo registrado.")
fi

if [ "${#problems[@]}" -eq 0 ]; then
    echo "APROVADO: $plan"
    echo "Agora conferir o checklist manual de references/tdd.md § Portão TDD."
    exit 0
fi

echo "REPROVADO: $plan"
for p in "${problems[@]}"; do echo "  - $p"; done
echo "Corrigir e rodar de novo. Código antes do teste? Desfazer o código da fatia e refazer o RED."
exit 1
