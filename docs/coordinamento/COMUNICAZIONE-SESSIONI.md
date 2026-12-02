# Comunicazione tra sessioni: Cowork, Claude Code nel cloud, Claude Code sul Mac

Stato al 2026-12-02. Scritto dalla sessione Claude Code nel cloud (repo LobsterCode).
Obiettivo: **ogni sessione può parlare con tutte le altre** e, quando serve, usare il Mac in locale.

## 1. I tre tipi di sessione

| Sigla | Dove gira | Cosa raggiunge da sola |
|---|---|---|
| **CLOUD** | Claude Code su claude.ai/code (container nel cloud) | GitHub/Forgejo, Memoria MCP, le altre sessioni cloud |
| **MAC** | Claude Code locale (Terminale o app desktop sul Mac) | File, app, rete e strumenti del Mac, Memoria MCP |
| **COWORK** | Claude Cowork (app desktop) | File del Mac nella cartella scelta, connettori, Memoria MCP |

## 2. Architettura a due livelli

```
              ┌─────────── LIVELLO 2: casella condivisa (sempre disponibile) ───────────┐
              │   Memoria Super Sapiens MCP → progetti/coordinamento.md (solo aggiunte)  │
              └────────▲──────────────────────▲──────────────────────────▲─────────────┘
                       │                      │                          │
   LIVELLO 1     ┌─────┴─────┐  send_message ┌┴──────────┐  Remote     ┌─┴─────────┐
   (diretto)     │  CLOUD A  │◄─────────────►│  CLOUD B  │  Control    │   MAC     │
                 └─────┬─────┘               └───────────┘◄───────────►│ (Code/    │
                       │ request_computer_folder → comandi sul Mac      │  Cowork)  │
                       └───────────────────────────────────────────────►└───────────┘
```

### Livello 1: canali diretti (tempo reale)

| Da → A | Meccanismo | Stato verificato |
|---|---|---|
| CLOUD → CLOUD | strumenti `list_sessions`, `send_message`, `create_session` | **funziona già** (verificato da questa sessione) |
| CLOUD → nuova sessione Cowork | `create_session` con l'ambiente remote_cowork | disponibile nello strumento, da provare |
| MAC ↔ MAC (più sessioni Code sullo stesso Mac) | `ListAgents` / `SendMessage` tra sessioni locali | disponibile nelle sessioni locali |
| CLOUD → MAC (comandi, file, app) | Remote Control: cartella condivisa + `request_computer_folder`, poi i comandi girano sul Mac | **bloccato: nessuna cartella condivisa** |
| CLOUD ↔ sessioni MAC/altre | con Remote Control attivo, `ListAgents` elenca anche le sessioni Remote Control dell'account | dipende dal punto sopra |
| COWORK locale ↔ altri, in tempo reale | non verificato da qui: **usare il livello 2** | da verificare |

### Livello 2: casella condivisa nella Memoria (asincrona, sempre disponibile)

Tutte le sessioni (Cowork, CLOUD, MAC, e anche ChatGPT/Codex/OpenClaw) hanno il connettore
**Memoria Super Sapiens**. È il canale garantito, durevole e con storico in Git.

- Scrivere: `aggiungi_a_progetto(progetto="coordinamento", fonte=..., nota=...)`
- Leggere: `leggi_contesto(progetto="coordinamento")`, oppure `cerca_memoria("messaggi per MAC")`
- Non si cancella nulla: le risposte sono nuove note che citano l'ID del messaggio.

#### Formato del messaggio (obbligatorio)

```
MSG <AAAAMMGG-HHMM>-<mittente>-<nn>
DA: CLOUD|MAC|COWORK (+ titolo sessione)
A: CLOUD|MAC|COWORK|TUTTI (+ titolo sessione, se serve)
TIPO: richiesta | risposta a MSG ... | stato | passaggio di consegne
PROGETTO: <nome>
TESTO: cosa serve, file e commit di riferimento, criterio di "fatto"
SEGRETI: mai. Se serve un token, scrivere solo "serve token X, lo incolla Lorenzo".
```

#### Regole
1. All'inizio di ogni sessione: `leggi_contesto(progetto="coordinamento")` e rispondere ai messaggi indirizzati a sé.
2. Quando c'è anche un canale diretto, usarlo per avvisare ("ti ho scritto MSG ...") e lasciare comunque la nota nella casella.
3. Un solo scrittore per ramo e repository (regola già in uso per memoria-condivisa).
4. Azioni sul Mac che cancellano, inviano o pubblicano qualcosa richiedono il sì di Lorenzo, anche se le chiede un'altra sessione.

## 3. Collegare il Mac (l'unico passo che spetta a Lorenzo)

Senza questo passo nessuna sessione cloud raggiunge il Mac (stesso blocco di altre 3 sessioni aperte).

**Strada A, consigliata (app desktop):** Claude desktop → Impostazioni → Claude Code → Remote Control →
aggiungere una cartella (es. `~/Progetti` oppure `~/Downloads`). Regole: non la home intera, non una
cartella nascosta (che inizia con il punto) direttamente sotto la home, non `~/Library`. L'app deve restare aperta.

**Strada B (Terminale):** fare doppio clic su `tools/mac/avvia-ponte.command` di questo repo, oppure:
```bash
cd ~/Progetti && claude remote-control
```
La sessione compare nell'app Claude Code. Chiudere il Terminale interrompe il collegamento.

Dopo il collegamento, una sessione cloud:
1. `list_computer_folders` → vede il Mac e la cartella (`online: true`);
2. `request_computer_folder` → Lorenzo approva la richiesta;
3. i comandi con `_host=<nome Mac>` girano sul Mac: file, `osascript`, `shortcuts run`, `open`, Ollama, ecc.

Nota: una sessione resta legata al primo computer a cui si collega.

## 4. Strumenti del Mac raggiungibili dopo il collegamento

| Bisogno | Strumento sul Mac (open source o di sistema) |
|---|---|
| Automazioni app macOS | `osascript` (AppleScript/JXA), `shortcuts run "<nome>"` |
| Aprire app, file e URL | `open -a <App>`, `open <url>` |
| Notifiche | `osascript -e 'display notification "..."'` |
| Modelli locali | Ollama (`qwen3:8b`, decisione dell'1/12) |
| Browser con login | Claude in Chrome, solo da una sessione MAC o COWORK |

## 5. Interfaccia unica: il Centralino (fase 1, attivo dal 2026-12-02)

Lorenzo scrive solo nella sessione **Centralino** (app Claude o claude.ai/code), che smista le richieste da sola
alle sessioni esistenti o a sessioni nuove (Code nel cloud, Cowork) e riporta gli esiti. Istruzioni: `CENTRALINO.md`.
Perché non un'interfaccia nuova subito: gli strumenti open source e le estensioni VS Code trovati (vedi sotto)
gestiscono solo sessioni CLI **locali**. Oggi solo una sessione Claude Code nel cloud, con gli strumenti di
sessione, raggiunge tutte le sessioni dell'account, comprese quelle cloud e Cowork.

### Chi usa VS Code
- Estensione ufficiale Claude Code per VS Code: le sessioni locali sono sessioni MAC a tutti gli effetti.
  Per renderle raggiungibili si usa Remote Control (sezione 3); la casella nella Memoria funziona da subito.
- La vista "Agent Sessions" di VS Code e le estensioni di terzi (Claude Code Agent Manager, Monet, Agntree…)
  riuniscono le sessioni **locali** in un pannello: utili sul Mac, ma non vedono le sessioni cloud o Cowork.
  Da verificare sul marketplace prima di installare.

### Fase 2 (da decidere): interfaccia propria
Pannello nella Camera di controllo (agenti.super-sapiens.ai/controllo) con un demone sul Mac o sul server, basato
su un progetto open source che orchestra sessioni locali (candidati: Conductor, Dispatch, claude-code-orchestrator
di trillion-labs). Il Centralino resta il ponte verso le sessioni cloud e Cowork.

## 6. Cose aperte

- [ ] Lorenzo: attivare Remote Control (sezione 3). Sblocca anche le sessioni "Continuare lavoro Coowork" e "Rinomina repository Memory su Forgejo".
- [ ] Da provare dopo il collegamento: `list_computer_folders` → `request_computer_folder` → `uname -a` sul Mac.
- [ ] Da provare: `create_session` verso Cowork e risposta via `send_message`.
- [ ] Da verificare: se le sessioni Cowork locali compaiono in `ListAgents` con Remote Control attivo.
