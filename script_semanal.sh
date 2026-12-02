#!/bin/bash

DIAS="${1:-7}"
MARCA="AUTO-SEMANAL"
README="README.md"

cd "$(dirname "$0")" || exit 1

if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "Error: esta carpeta no es un repositorio git"
    exit 1
fi

if [ -z "$(git config user.name)" ]; then
    git config user.name "Script semanal"
    git config user.email "script@semanal.local"
fi

RAMA=$(git rev-parse --abbrev-ref HEAD)
FECHA=$(date +"%Y-%m-%d %H:%M")

if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit -q -m "$MARCA: cambios de la semana"
    echo "Se confirmaron los cambios pendientes."
fi

COMMITS=$(git log --since="$DIAS days ago" --invert-grep --grep="$MARCA" --oneline 2> /dev/null | wc -l | tr -d ' ')

LINEAS=$(git log --since="$DIAS days ago" --numstat --format="" -- . ":(exclude)$README" 2> /dev/null \
    | awk '{ suma += $1 + $2 } END { print suma + 0 }')

if [ "$COMMITS" -eq 0 ]; then
    RESUMEN="ALERTA: no se realizaron commits en los ultimos $DIAS dias"
else
    RESUMEN="Lineas modificadas en los ultimos $DIAS dias: $LINEAS ($COMMITS commits)"
fi
echo "$RESUMEN"

if ! grep -q "^## Registro semanal" "$README" 2> /dev/null; then
    printf '\n## Registro semanal\n\n' >> "$README"
fi
echo "- $FECHA: $RESUMEN" >> "$README"

git add "$README"
git commit -q -m "$MARCA: registro en README"

if git push -q origin "$RAMA"; then
    echo "Cambios enviados a GitHub (rama $RAMA)."
else
    echo "Error: no se pudo enviar a GitHub"
    exit 1
fi
