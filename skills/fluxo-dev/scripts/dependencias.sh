#!/usr/bin/env sh
# Fluxo-Dev - verifica e instala as skills de que o fluxo depende (Mac/Linux/Git Bash).
# Uso:
#   dependencias.sh                  lista o que esta instalado e o que falta
#   dependencias.sh --instalar       instala so as que faltam
#   dependencias.sh --atualizar      reinstala todas na versao mais recente
#   dependencias.sh --com-navegador  tambem instala o programa agent-browser + Chrome (~200 MB)
#   dependencias.sh --destino <dir>  pasta de skills (padrao: ~/.claude/skills)
set -u

DESTINO="$HOME/.claude/skills"
INSTALAR=0; ATUALIZAR=0; NAVEGADOR=0
while [ $# -gt 0 ]; do
  case "$1" in
    --instalar) INSTALAR=1 ;;
    --atualizar) ATUALIZAR=1 ;;
    --com-navegador) NAVEGADOR=1 ;;
    --destino) shift; DESTINO="$1" ;;
    *) echo "opcao desconhecida: $1"; exit 2 ;;
  esac
  shift
done

# nome da skill | repositorio GitHub de origem
# (ja vem com o Claude Code: simplify, code-review, security-review, init)
DEPS="grilling|mattpocock/skills
grill-me|mattpocock/skills
domain-modeling|mattpocock/skills
codebase-design|mattpocock/skills
tdd|mattpocock/skills
improve-codebase-architecture|mattpocock/skills
captain-software|danilloadao-hash/fluxo-dev
impeccable|pbakaus/impeccable
design-everyday-things|wondelai/skills
apple-design|emilkowalski/skills
frontend-design|anthropics/skills
agent-browser|vercel-labs/agent-browser"

tem() { [ -f "$DESTINO/$1/SKILL.md" ]; }

echo "Pasta de skills: $DESTINO"
total=0; ok=0
echo "$DEPS" | while IFS='|' read -r n r; do
  if tem "$n"; then s="OK      "; else s="FALTANDO"; fi
  printf '  [%s] %-30s (%s)\n' "$s" "$n" "$r"
done
for n in $(echo "$DEPS" | cut -d'|' -f1); do
  total=$((total + 1)); tem "$n" && ok=$((ok + 1))
done
echo "Instaladas: $ok de $total"

[ $INSTALAR -eq 1 ] || [ $ATUALIZAR -eq 1 ] || exit 0

for cmd in curl unzip; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Necessario: $cmd"; exit 1; }
done

mkdir -p "$DESTINO"
TMP=$(mktemp -d 2>/dev/null || mktemp -d -t fluxo-dev)
trap 'rm -rf "$TMP"' EXIT
ERROS=""

baixar() { # repo -> imprime pasta extraida (com cache)
  d="$TMP/$(echo "$1" | tr '/' '_')"
  if [ ! -d "$d/x" ]; then
    mkdir -p "$d"
    curl -fsSL "https://github.com/$1/archive/HEAD.zip" -o "$d/repo.zip" || return 1
    unzip -q "$d/repo.zip" -d "$d/x" || return 1
  fi
  echo "$d/x"
}

achar() { # raiz nome -> pasta da skill (prefere a copia do Claude Code)
  lista=$(find "$1" -type d -name "$2" 2>/dev/null | grep -Ev '/tests?/' | while read -r p; do
    [ -f "$p/SKILL.md" ] && echo "$p"; done)
  [ -n "$lista" ] || return 1
  c=$(echo "$lista" | grep '/\.claude/skills/' | head -n 1)
  [ -n "$c" ] && { echo "$c"; return 0; }
  echo "$lista" | awk '{ print length, $0 }' | sort -n | head -n 1 | cut -d' ' -f2-
}

for linha in $(echo "$DEPS" | tr ' ' '_'); do
  n=${linha%%|*}; r=${linha#*|}
  if [ $ATUALIZAR -eq 0 ] && tem "$n"; then continue; fi
  echo "Instalando $n ..."
  raiz=$(baixar "$r") || { ERROS="$ERROS\n  $n: falha ao baixar $r"; continue; }
  src=$(achar "$raiz" "$n") || { ERROS="$ERROS\n  $n: nao encontrada em $r"; continue; }
  rm -rf "${DESTINO:?}/$n"
  cp -R "$src" "$DESTINO/$n"
done

if [ $NAVEGADOR -eq 1 ]; then
  echo "Instalando programa agent-browser + Chrome de automacao ..."
  { npm i -g agent-browser && agent-browser install; } || ERROS="$ERROS\n  agent-browser (programa): falhou"
fi

if [ -n "$ERROS" ]; then
  printf 'ERROS:%b\n' "$ERROS"
  exit 1
fi
echo "Concluido. Abra uma nova sessao do Claude Code para carregar as skills."
