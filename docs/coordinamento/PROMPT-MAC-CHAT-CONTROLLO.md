# Istruzioni per Claude Code sul Mac: chat tipo Claude nella Camera di controllo

Da incollare in Claude Code locale (vedi il comando in fondo). Scritto il 2026-12-02 dalla sessione cloud
"Claude Code e Coowork comunicazione".

---

OBIETTIVO: Lorenzo vuole scrivere in UN'UNICA interfaccia web, molto simile a Claude, raggiungibile dalla
Camera di controllo (https://agenti.super-sapiens.ai/controllo/). Dietro: smistamento automatico delle
richieste e sessioni Claude Code in parallelo, una per progetto.

PRIMA DI TUTTO
1. Leggi la Memoria Super Sapiens: leggi_contesto(progetto="infrastruttura") e leggi_contesto(progetto="coordinamento").
   Se non hai il connettore Memoria, dimmelo e prosegui con i dati qui sotto.
2. Controlla di raggiungere il server delle app (10.66.0.1, via VPN/SSH come nelle sessioni precedenti). Se non ci arrivi, fermati e dimmi esattamente cosa manca.
3. Su ogni server: fai un backup dei file prima di modificarli (es. /opt/controllo → /opt/controllo-prec-AAAAMMGG) e annota tutto in /root/COORDINAMENTO-log-claude.txt.

DATI NOTI (dalla Memoria, da verificare)
- La Camera di controllo è il contenitore camera-controllo (node:20-alpine) con i file in /opt/controllo (server.mjs, public/, catalogo.json, installa.sh).
- La rotta Traefik è /data/coolify/proxy/dynamic/agenti-controllo.yaml, con i middleware agenti-sicurezza + agenti-2fa (forwardAuth Authelia).
- Il cookie Authelia copre solo agenti.super-sapiens.ai: usare un PERCORSO su quel dominio (es. /chat/), niente nuovo dominio.

PIANO
A) Interfaccia: installare CloudCLI UI (open source, https://github.com/siteboon/claudecodeui, pacchetto npm
   @siteboon/claude-code-ui, richiede Node 22+). È un'interfaccia web tipo Claude per Claude Code, con
   progetti e sessioni multiple. Prima leggi il README della versione attuale e verifica:
   - se supporta un percorso base (/chat/) dietro proxy. Se non lo supporta, proponi una soluzione
     (es. un sottopercorso con riscrittura in Traefik, verificata) PRIMA di cambiare l'instradamento;
   - il suo sistema di login, da tenere attivo IN AGGIUNTA ad Authelia.
   Installalo in un contenitore Docker dedicato (Node 22), con utente non root, porta legata solo a 127.0.0.1
   o alla rete interna, limiti di memoria, volume persistente per ~/.claude e per una cartella di lavoro
   dedicata (es. /srv/chat-lavoro). Niente montaggio di / o della home di root.
   Rotta Traefik nuova (file separato, es. agenti-chat.yaml) con GLI STESSI middleware agenti-sicurezza + agenti-2fa.
   Verifica: senza login → 302 verso Authelia; con login → la UI si apre.
B) Accesso a Claude sul server: NON incollare né scrivere credenziali. Fermati e chiedi a Lorenzo di fare
   lui l'accesso, scegliendo tra: (1) chiave API della Console Anthropic (strada consigliata dalla
   documentazione dell'Agent SDK); (2) il suo piano Claude, entrando con /login nel contenitore. L'uso è
   personale, solo di Lorenzo.
C) Smistamento: nella cartella di lavoro crea un progetto "centralino" con un CLAUDE.md che:
   - legge la richiesta, la separa per progetto e la manda alla sessione del progetto giusto (una
     cartella per progetto sotto /srv/chat-lavoro), lanciando sessioni in parallelo in background
     (claude -p con --resume quando la sessione esiste già) e riportando gli esiti in sintesi;
   - per ciò che riguarda le sessioni nel cloud o Cowork, scrive un messaggio nella casella della
     Memoria (progetto "coordinamento", formato MSG di docs/coordinamento/COMUNICAZIONE-SESSIONI.md
     nel repo SuperSapiensAi/LobsterCode, ramo claude/admiring-ritchie-b9g0rv), che il Centralino cloud legge;
   - regole: niente segreti in chiaro; niente azioni che cancellano, inviano o pubblicano senza il sì di Lorenzo.
   Verifica i flag di claude -p / --resume con `claude --help` sulla versione installata prima di scriverli nel CLAUDE.md.
D) Camera di controllo: aggiungi in catalogo.json una voce o un pulsante "Chat" verso /chat/, seguendo lo
   schema delle voci esistenti; riavvia il contenitore e verifica che il pulsante appaia e funzioni.
E) Alla fine: salva_riassunto nella Memoria (progetto "infrastruttura") con i file toccati, le verifiche
   fatte e le cose aperte; scrivi nella casella "coordinamento" un MSG "Chat nella Camera di controllo attiva".

REGOLE DI LORENZO: zero perdita di dati, backup prima di modificare, controlla le dipendenze, verifica prima di
dire "fatto", nessuna invenzione, aggiornami se un passo dura più di un minuto, e metti in fondo
alla risposta ciò che serve da lui.

---

## Comando da lanciare nel Terminale del Mac

```bash
cd ~ && claude "Leggi ed esegui le istruzioni in https://github.com/SuperSapiensAi/LobsterCode/blob/claude/admiring-ritchie-b9g0rv/docs/coordinamento/PROMPT-MAC-CHAT-CONTROLLO.md (sezione tra le due righe ---). Se non riesci ad aprire il link, dimmelo e incollerò io il testo."
```
