#!/usr/bin/env bash
# Instala el hook de Gitleaks para todos los repos de esta máquina (core.hooksPath global).
#   bash hooks/install.sh            instala o actualiza
#   bash hooks/install.sh --remove   lo quita y deja git como estaba
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/git/hooks-retgas"
current="$(git config --global --get core.hooksPath || true)"

if [ "${1:-}" = "--remove" ]; then
  if [ "$current" = "$dest" ]; then git config --global --unset core.hooksPath; fi
  rm -rf "$dest"
  echo "Hook de Gitleaks quitado."
  exit 0
fi

if [ -n "$current" ] && [ "$current" != "$dest" ]; then
  echo "Ya hay un core.hooksPath global ($current). No lo piso: revísalo a mano." >&2
  exit 1
fi

if ! command -v gitleaks >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    brew install gitleaks
  else
    echo "Instala gitleaks (https://github.com/gitleaks/gitleaks#installing) y vuelve a correr esto." >&2
    exit 1
  fi
fi

mkdir -p "$dest"
install -m 0755 "$src/pre-commit" "$dest/pre-commit"
install -m 0755 "$src/chain" "$dest/chain"
# Los demás hooks solo encadenan al del repo, para que sigan funcionando como antes.
for h in applypatch-msg pre-applypatch post-applypatch pre-merge-commit prepare-commit-msg \
  commit-msg post-commit pre-rebase post-checkout post-merge pre-push post-rewrite \
  pre-auto-gc reference-transaction push-to-checkout; do
  ln -sf chain "$dest/$h"
done
git config --global core.hooksPath "$dest"

echo "Listo: Gitleaks revisa cada commit en todos los repos de esta máquina ($(gitleaks version))."
echo "Ojo: un repo con core.hooksPath propio (local) no usa este hook; agrégale gitleaks a su pre-commit."
