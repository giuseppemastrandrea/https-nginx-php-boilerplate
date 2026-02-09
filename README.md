# Documentazione Tecnica: Architettura Docker LEMP (Nginx, PHP, MySQL, SSL)

Questo repository contiene un ambiente di sviluppo containerizzato basato sullo stack **LEMP** (Linux, Nginx, MySQL, PHP-FPM).
Il progetto è configurato per simulare un ambiente di produzione reale, includendo la crittografia del traffico tramite protocollo **HTTPS** e la segregazione dei servizi.

## Architettura del Sistema

L'architettura è composta da tre servizi distinti, orchestrati tramite Docker Compose:

1.  **Web Server (Nginx):** Agisce come *Reverse Proxy*. Gestisce la terminazione SSL (decifra il traffico HTTPS) e serve i file statici. Le richieste per file dinamici (.php) vengono inoltrate al container applicativo.
2.  **Application Server (PHP-FPM):** Esegue il codice sorgente PHP. È isolato dalla rete pubblica e comunica solo con Nginx e il Database. Include l'estensione `mysqli` per la persistenza dei dati.
3.  **Database Server (MySQL):** Memorizza i dati in modo persistente tramite volumi Docker.

---

## Prerequisiti Software

Per eseguire l'ambiente è necessario disporre di:
* Docker Desktop (o Docker Engine con plugin Compose).
* Un terminale di sistema (Bash, PowerShell o CMD).

---

## Guida all'Installazione e Configurazione

Seguire i passaggi sottostanti per inizializzare l'ambiente.

### 1. Configurazione delle Variabili d'Ambiente (Sicurezza)

Per aderire alle best practice di sicurezza, le credenziali (password del database, nomi utenti) non sono salvate nel codice, ma gestite tramite variabili d'ambiente.

1. Individuare il file `.env.example` nella cartella principale.
2. Creare una copia di tale file e rinominarla in `.env`.
3. (Opzionale) Modificare i valori all'interno del file `.env` per personalizzare le password.

**Nota Didattica:** Il file `.env` è escluso dal versionamento (tramite `.gitignore`) per evitare che le password sensibili vengano pubblicate su repository pubblici.

### 2. Generazione del Certificato SSL

Per abilitare il protocollo HTTPS in locale (`localhost`), è necessario generare un certificato crittografico. Poiché non disponiamo di un'autorità di certificazione (CA) pubblica, genereremo un certificato "Autofirmato" (Self-Signed) utilizzando OpenSSL.

Eseguire il comando appropriato per il proprio sistema operativo nella root del progetto:

**Sistemi Linux / Mac / Windows (PowerShell):**
```bash
docker run --rm -v "${PWD}/certs":/certs alpine/openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/server.key -out /certs/server.crt -subj "/CN=localhost"
```

**Sistemi Windows (Prompt dei Comandi - cmd.exe):**
```cmd
docker run --rm -v "%cd%\certs":/certs alpine/openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/server.key -out /certs/server.crt -subj "/CN=localhost"
```

**Spiegazione del comando:** Viene avviato un container temporaneo (`alpine/openssl`) che genera una chiave privata (`server.key`) e un certificato pubblico (`server.crt`). Questi file vengono salvati nella cartella locale `/certs` tramite un volume di tipo bind mount.

### 3. Avvio dei Servizi

Per scaricare le immagini, compilare il container PHP e avviare l'infrastruttura, eseguire:

```bash
docker compose up -d --build
```

Al primo avvio, il database verrà inizializzato automaticamente importando lo script SQL presente nella cartella `/sql`.

---

## Accesso e Utilizzo

### Interfaccia Web

Aprire il browser e navigare all'indirizzo:
**https://localhost**

**Gestione dell'Avviso di Sicurezza:**
Visitando il sito, il browser mostrerà un avviso ("La connessione non è privata").
* **Causa:** Il certificato è autofirmato e non validato da un'autorità terza garante (come Verisign o Let's Encrypt).
* **Soluzione:** Questo comportamento è atteso in ambiente di sviluppo. È necessario procedere manualmente (cliccare su "Avanzate" e poi "Procedi su localhost" o digitare `thisisunsafe` in Chrome).

### Accesso al Database

Le credenziali per la connessione sono definite nel file `.env`.

* **Host (interno a Docker):** Usare `db` come hostname se ci si connette da uno script PHP.
* **Host (esterno):** Usare `localhost` se ci si connette con un client come DBeaver (richiede che la porta 3306 sia esposta nel file docker-compose).

---

## Struttura del Repository

* `.env`: File di configurazione delle credenziali (non versionato).
* `docker-compose.yml`: File di orchestrazione che definisce i servizi e le reti.
* `Dockerfile`: Definizione dell'immagine personalizzata per PHP-FPM.
* `certs/`: Directory contenente i certificati SSL generati.
* `config/`: File di configurazione per il server Nginx (`nginx.conf`).
* `src/`: Codice sorgente dell'applicazione web (PHP, HTML, CSS).
* `sql/`: Script SQL eseguiti automaticamente all'avvio del container database.

---

## Gestione del Ciclo di Vita

**Arresto dei servizi:**
Ferma l'esecuzione dei container mantenendo i dati del database salvati.
```bash
docker compose down
```

**Reset completo (Distruzione Dati):**
Ferma i container e rimuove i volumi persistenti. Attenzione: il database verrà cancellato e ricreato da zero al prossimo avvio.
```bash
docker compose down -v
```

**Visualizzazione Log:**
Per il debug in tempo reale.
```bash
docker compose logs -f
```