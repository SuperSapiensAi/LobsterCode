#!/bin/bash
# Avvia Claude Code in modalità Remote Control nella cartella scelta, così
# le sessioni cloud e l'app Claude possono lavorare su questo Mac.
# Uso: doppio clic (usa ~/Progetti) oppure: ./avvia-ponte.command /percorso/cartella
set -euo pipefail

CARTELLA="${1:-$HOME/Progetti}"

if ! command -v claude >/dev/null 2>&1; then
  echo "Claude Code non è installato (comando 'claude' non trovato)."
  echo "Installalo seguendo https://code.claude.com/docs e riprova."
  read -r -p "Premi Invio per chiudere..." _
  exit 1
fi

# Regole di Remote Control: niente home intera, niente cartelle nascoste sotto la home, niente ~/Library.
case "$CARTELLA" in
  "$HOME"|"$HOME/") echo "Non condividere tutta la home: scegli una sottocartella."; exit 1 ;;
  "$HOME"/.*|"$HOME/Library"*) echo "Cartella non ammessa da Remote Control: $CARTELLA"; exit 1 ;;
esac

if [ ! -d "$CARTELLA" ]; then
  echo "La cartella $CARTELLA non esiste."
  read -r -p "La creo? [s/N] " r
  [ "$r" = "s" ] || exit 1
  mkdir -p "$CARTELLA"
fi

cd "$CARTELLA"
echo "Ponte attivo su: $CARTELLA  (chiudi questa finestra per staccarlo)"
exec claude remote-control
