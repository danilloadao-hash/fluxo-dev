#!/usr/bin/env sh
# Fluxo-Dev - instalacao completa no Mac/Linux (fluxo-dev + captain-software + dependencias).
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/danilloadao-hash/fluxo-dev/main/install.sh | sh
# Para incluir o agent-browser (programa + Chrome, ~200 MB):
#   curl -fsSL https://raw.githubusercontent.com/danilloadao-hash/fluxo-dev/main/install.sh | FLUXO_DEV_NAVEGADOR=1 sh
set -e

DESTINO="$HOME/.claude/skills"
TMP=$(mktemp -d 2>/dev/null || mktemp -d -t fluxo-dev-inst)
trap 'rm -rf "$TMP"' EXIT

echo "Baixando fluxo-dev ..."
curl -fsSL "https://github.com/danilloadao-hash/fluxo-dev/archive/HEAD.zip" -o "$TMP/repo.zip"
unzip -q "$TMP/repo.zip" -d "$TMP/x"
SKILLS=$(find "$TMP/x" -mindepth 2 -maxdepth 2 -type d -name skills | head -n 1)
mkdir -p "$DESTINO"
for n in fluxo-dev captain-software; do
  rm -rf "${DESTINO:?}/$n"
  cp -R "$SKILLS/$n" "$DESTINO/$n"
  echo "  $n instalada"
done

if [ "${FLUXO_DEV_NAVEGADOR:-0}" = "1" ]; then
  sh "$DESTINO/fluxo-dev/scripts/dependencias.sh" --instalar --com-navegador
else
  sh "$DESTINO/fluxo-dev/scripts/dependencias.sh" --instalar
fi
