#!/usr/bin/env bash
#
# Draivv × Ciclo Fapril — publicação num único comando.
#
#   bash deploy.sh
#
# Faz, por esta ordem: verifica ferramentas → commit → repositório privado
# no GitHub → deploy de produção na Vercel → devolve o URL.
#
# É seguro correr as vezes que quiseres. Na segunda vez em diante limita-se
# a enviar as alterações novas e a republicar.
#
# Configurável por variável de ambiente:
#   GH_OWNER=outra-conta bash deploy.sh
#   REPO_NAME=outro-nome bash deploy.sh

set -euo pipefail

GH_OWNER="${GH_OWNER:-felippe-hub}"
REPO_NAME="${REPO_NAME:-draivv-ciclo-fapril}"
BRANCH="main"

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── cores ───────────────────────────────────────────────────────────────
if [ -t 1 ]; then
  B=$'\033[1m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; D=$'\033[2m'; N=$'\033[0m'
else
  B=""; G=""; Y=""; R=""; D=""; N=""
fi
ok()   { printf "%s  ✓%s %s\n" "$G" "$N" "$1"; }
info() { printf "%s  ·%s %s\n" "$D" "$N" "$1"; }
warn() { printf "%s  !%s %s\n" "$Y" "$N" "$1"; }
die()  { printf "\n%s  ✗ %s%s\n\n" "$R" "$1" "$N"; exit 1; }
step() { printf "\n%s%s%s\n" "$B" "$1" "$N"; }

printf "\n%s  Draivv × Ciclo Fapril — publicação%s\n" "$B" "$N"
printf "%s  %s/%s%s\n" "$D" "$GH_OWNER" "$REPO_NAME" "$N"

# ── 1. ferramentas ──────────────────────────────────────────────────────
step "1/5  Ferramentas"

command -v git >/dev/null 2>&1 || die "git não encontrado. Instala com: brew install git"

if ! command -v gh >/dev/null 2>&1; then
  die "GitHub CLI não encontrada. Instala com: brew install gh"
fi

if ! command -v vercel >/dev/null 2>&1; then
  warn "Vercel CLI não encontrada — vou usar 'npx vercel'."
  VERCEL="npx --yes vercel"
else
  VERCEL="vercel"
fi
ok "git, gh e vercel disponíveis"

# ── 2. autenticação (fazes tu, não o script) ────────────────────────────
step "2/5  Autenticação"

if ! gh auth status >/dev/null 2>&1; then
  die "Não estás autenticado no GitHub.
     Corre primeiro:  gh auth login
     Depois volta a correr este script."
fi
ok "GitHub autenticado como $(gh api user --jq .login 2>/dev/null || echo '?')"

if ! $VERCEL whoami >/dev/null 2>&1; then
  die "Não estás autenticado na Vercel.
     Corre primeiro:  $VERCEL login
     Depois volta a correr este script."
fi
ok "Vercel autenticada como $($VERCEL whoami 2>/dev/null | tail -1)"

# ── 3. aviso sobre as fotografias ───────────────────────────────────────
missing=0
for f in felippe caturna osanai; do
  [ -f "fotos/$f.jpg" ] || missing=$((missing+1))
done
if [ "$missing" -gt 0 ]; then
  warn "Faltam $missing de 3 fotografias em fotos/ — a secção da equipa vai"
  warn "mostrar monogramas. Não impede a publicação; vê fotos/LEIA-ME.txt."
fi

# ── 4. git ──────────────────────────────────────────────────────────────
step "3/5  Git"

if [ ! -d .git ]; then
  git init -q -b "$BRANCH"
  ok "repositório iniciado"
else
  git symbolic-ref -q HEAD >/dev/null 2>&1 || git checkout -q -b "$BRANCH"
  current=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "$BRANCH")
  [ "$current" = "$BRANCH" ] || git branch -M "$BRANCH"
  info "repositório já existia"
fi

git add -A
if git diff --cached --quiet 2>/dev/null; then
  info "sem alterações para registar"
else
  git commit -qm "Proposta Draivv × Ciclo Fapril — $(date '+%Y-%m-%d %H:%M')"
  ok "commit criado"
fi

step "4/5  GitHub"

if git remote get-url origin >/dev/null 2>&1; then
  info "remote origin já configurado"
  git push -u origin "$BRANCH" --quiet
  ok "alterações enviadas"
else
  if gh repo view "$GH_OWNER/$REPO_NAME" >/dev/null 2>&1; then
    git remote add origin "https://github.com/$GH_OWNER/$REPO_NAME.git"
    git push -u origin "$BRANCH" --quiet
    ok "ligado ao repositório existente e enviado"
  else
    gh repo create "$GH_OWNER/$REPO_NAME" \
      --private \
      --source=. \
      --remote=origin \
      --description="Proposta comercial Draivv para a Ciclo Fapril, S.A." \
      --push >/dev/null
    ok "repositório privado criado e enviado"
  fi
fi
info "https://github.com/$GH_OWNER/$REPO_NAME"

# ── 5. vercel ───────────────────────────────────────────────────────────
step "5/5  Vercel"

if [ ! -f .vercel/project.json ]; then
  $VERCEL link --yes --project "$REPO_NAME" >/dev/null 2>&1 \
    || die "Falhou a ligação do projeto na Vercel. Corre '$VERCEL link' à mão e repete."
  ok "projeto ligado"
else
  info "projeto já ligado"
fi

info "a publicar…"
URL=$($VERCEL deploy --prod --yes 2>/dev/null | tail -1)

if [ -z "${URL:-}" ]; then
  die "O deploy não devolveu URL. Corre '$VERCEL deploy --prod' para ver o erro completo."
fi

printf "\n%s  ────────────────────────────────────────────%s\n" "$G" "$N"
printf "%s  Publicado%s\n" "$B" "$N"
printf "  %s%s%s\n" "$B" "$URL" "$N"
printf "%s  ────────────────────────────────────────────%s\n\n" "$G" "$N"

if [ "$missing" -gt 0 ]; then
  warn "Lembra-te das fotografias antes de enviares o link ao cliente."
  echo
fi
