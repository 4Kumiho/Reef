zzi di tutto quandto e <p align="center">
  <img src="docs/logo.png" width="150" alt="Reef Staff">
</p>

<h1 align="center">Reef Café · App Staff</h1>

<p align="center">
  Il programma della cassa del <b>Reef Café</b> (Borgo Santa Caterina 25, Bergamo), per il <b>computer</b>:<br>
  <b>tavoli</b> con il conto che si calcola da solo e <b>pagamenti separati</b>,<br>
  e un <b>menu modificabile</b> (prezzi, prodotti nuovi, prodotti tolti).<br>
  Funziona <b>senza internet</b> e tiene tutti i dati <b>sul computer</b>.
</p>

<p align="center">
  <img src="docs/screenshots/pc-home.jpg" width="720" alt="Pagina iniziale">
</p>

---

## 💻 Come si avvia (1 minuto, una volta sola)

Serve un computer con **Windows 10 o 11**. Non c'è niente da installare.

1. Scarica la cartella: in alto in questa pagina **Code** → **Download ZIP**.
2. Apri il file ZIP e trascina la cartella **Reef** dove vuoi tenerla, per esempio in **Documenti**. ⚠️ Non lasciarla dentro lo ZIP.
3. Nella cartella fai **doppio clic su `Reef Staff.exe`**. Fatto ✅

> **La prima volta Windows potrebbe mostrare «Windows ha protetto il PC».**
> È normale per i programmi scaricati da internet: clicca **Ulteriori informazioni** → **Esegui comunque**.
> Non lo chiederà più.

💡 **Icona sul desktop**: clic destro su `Reef Staff.exe` → **Mostra altre opzioni** → **Invia a** → **Desktop (crea collegamento)**.
Puoi anche trascinare l'icona sulla barra delle applicazioni.

L'app si apre a tutto schermo. All'avvio ci mette qualche secondo.

---

## 🗂️ Dove sono i dati

Tutto viene salvato **subito** in una cartella **`dati`**, accanto a `Reef Staff.exe`:

| File | Cosa contiene |
|---|---|
| `dati/tavoli.json` | I tavoli aperti con i loro ordini |
| `dati/menu.json` | Il menu con le modifiche fatte dall'app (compare dopo la prima modifica) |
| `dati/cronologia/` | La **cronologia**: i tavoli chiusi con i loro pagamenti, un file per mese (es. `2026-10.json`) |
| `dati/menu-carta.json` | Il **menu cartaceo** modificato dall'app (compare dopo il primo **Salva**) |
| `dati/eventi.json` | Le serate segnate come **evento** nella Cronologia |
| `dati/cronologia-chiave.json` | La password della Cronologia (solo la sua impronta, mai la password in chiaro) |
| `dati/*.bak` | La copia precedente di ogni file, nel caso qualcosa vada storto |

- Se chiudi l'app o spegni il computer **non perdi niente**.
- **Non cancellare la cartella `dati`**: dentro c'è anche tutta la cronologia degli incassi. Per spostare l'app su un altro computer, copia **tutta** la cartella (exe + `dati`).
- Se la cartella non si può scrivere (per esempio dentro *Programmi*), i dati vanno in `%LOCALAPPDATA%\Reef Staff\dati`.

---

## 🍺 Come si usa

### 1. Pagina iniziale
Le foto del locale scorrono dietro il logo. Sotto ci sono quattro riquadri:
- **Tavoli**: quanti sono aperti e quanto c'è da incassare;
- **Modifica menu**: prezzi, prodotti nuovi, prodotti tolti;
- **Visualizza menu**: il menu cartaceo del locale da sfogliare, modificare e scaricare in PDF per stamparlo;
- **Cronologia** (con password): tavoli chiusi, incassi per serata, eventi, prodotti più e meno venduti.

Le stesse quattro voci sono anche in alto a destra in ogni pagina.

### 2. Arriva un tavolo → **+ Nuovo tavolo** (oppure il tasto **N**)
L'app propone già il primo nome libero (*Tavolo 1*, *Tavolo 2*…): premi **Invio** oppure scrivi il nome che vuoi (*Bancone*, *Esterno 2*…).

### 3. Segna cosa prendono
A destra c'è il menu diviso in gruppi come il menu cartaceo: **Aperitivi**, **Cocktail**, **Birre**, **Vini & Bollicine**,
**Gin, Vodka, Rum & Whisky**, **Amari, Liquori & Shot**, **Analcolici & Caffè**, **Cucina**, **Paninoteca**. Clicca un prodotto e si aggiunge all'ordine: **il totale si aggiorna da solo**.
Con **−** e **+** cambi le quantità.

<p align="center"><img src="docs/screenshots/pc-tavolo.jpg" width="720" alt="Ordine del tavolo"></p>

**Il modo più veloce, con la tastiera:** appena apri un tavolo puoi già scrivere. Scrivi *spritz*, *loburg*, *nirvana*, *patatine*…
e premi **Invio** per aggiungere il primo risultato. Il tasto **/** riporta il cursore nella ricerca.

Per i **panini** si sceglie il formato: **Panino**, **Piadina** o **Focaccia**, ognuno col suo prezzo (anche con i tasti **1**, **2**, **3**).

<p align="center"><img src="docs/screenshots/pc-scelta-panino.jpg" width="720" alt="Scelta del formato del panino"></p>

Serve qualcosa che non è nel menu? **+ Voce libera** in fondo all'elenco: scrivi nome e prezzo.

### 4. Pagano separati → **Paga separato**
Seleziona cosa paga la persona alla cassa (con **+** e **−** su ogni riga). Vedi subito **quanto incassare** e **quanto resta**.
Premi **Incassa** e quelle voci spariscono dal tavolo. Ripeti per la persona successiva.

<p align="center"><img src="docs/screenshots/pc-paga-separato.jpg" width="720" alt="Paga separato"></p>

### 5. Pagano tutto → **Chiudi tavolo**
Ti mostra il totale da incassare e, confermando, elimina il tavolo.

### 6. Tutti i tavoli aperti
Dalla scheda **Tavoli** vedi tutti i tavoli con articoli, da quanto sono aperti e il totale.

<p align="center"><img src="docs/screenshots/pc-tavoli.jpg" width="720" alt="Lista tavoli"></p>

### 7. Mostrare il menu del locale → **Visualizza menu**
Le pagine del menu cartaceo, una sotto l'altra: si scorrono con la rotellina del mouse.
Con **−** e **+** in alto a destra (o i tasti **−** e **+**) cambi lo zoom; cliccando sulla percentuale torni al 100%.

- **Scarica PDF**: salva il menu in PDF (formato A4, pronto da stampare) dove vuoi, per esempio in *Documenti* o su una chiavetta.
- **Modifica pagine**: apre l'editor del menu cartaceo (vedi sotto).

**Modificare il menu cartaceo.** Le pagine sono le stesse del menu fatto con Canva (stessi caratteri, foto e logo),
ma i testi si cambiano dall'app, senza Canva:
- In alto scegli la **pagina**; a sinistra ci sono le sue righe, a destra l'**anteprima** che si aggiorna mentre scrivi.
- Ogni riga ha un **tipo**: *Voce con prezzo* (nome, descrizione, fino a 3 prezzi), *Titolo*, *Sottotitolo*,
  *Nomi dei prezzi* (es. PICCOLA / MEDIA sopra le colonne dei prezzi), *Testo*, *Riquadro* (il riquadro dorato),
  *Foto in fondo* e *Spazio vuoto*.
- Ogni riga va a **tutta larghezza**, nella colonna di **sinistra** o in quella di **destra**: le righe di sinistra e di destra
  una dopo l'altra formano le due colonne con la linea nera in mezzo.
- Con **↑ ↓** sposti una riga, con **+** ne aggiungi una sotto, con **✕** la togli. Le pagine si aggiungono, si spostano e si eliminano
  con i pulsanti sopra le righe. Copertina e chiusura sono foto fisse: si possono spostare o togliere, non modificare.
- Se una pagina è troppo piena il testo si **rimpicciolisce da solo** per starci (sotto l'anteprima c'è scritto di quanto);
  se avanza spazio, le righe si distanziano un po' di più.
- **Salva** (o **Ctrl+S**) rende definitive le modifiche: si vedono in *Visualizza menu* e nel PDF. **Annulla modifiche** torna
  all'ultimo salvataggio, **Menu originale** rimette il menu com'è nell'app.
- Il menu cartaceo è separato da **Modifica menu** (i prezzi usati per i tavoli): se cambi un prezzo, cambialo in tutti e due.

<p align="center"><img src="docs/screenshots/pc-menu-cartaceo.jpg" width="720" alt="Modifica del menu cartaceo"></p>

<p align="center"><img src="docs/screenshots/pc-visualizza-menu.jpg" width="720" alt="Visualizza menu"></p>

### 8. Cronologia (titolare)
**Password.** Gli incassi sono riservati: la Cronologia si apre solo con la **password del titolare**.
- La **prima volta** che apri la Cronologia scegli la password (almeno 4 caratteri, da scrivere due volte).
- Si cambia solo da dentro la Cronologia, con **Password**. Con **Blocca** la richiudi subito.
- Si richiude da sola quando vai in un'altra pagina o riduci a icona la finestra.
- C'è anche una **password di riserva del proprietario** (la stessa dell'app Déjà Vu): apre sempre la Cronologia,
  anche se la password del titolare è stata dimenticata. Non si può cambiare dall'app.
- La pagina iniziale non mostra più l'incasso di stasera: si vede solo dentro la Cronologia.

Tutto resta **su questo computer**, nella cartella `dati`: niente va online e non serve internet.

Tutto quello che viene incassato resta salvato: ogni **Incassa** di *Paga separato* e ogni **Chiudi tavolo**
(che vuol dire «pagato tutto»), con data, ora e prodotti. I prodotti tolti con **−** prima del pagamento non contano.

Una **serata** va dalle **8:00 alle 7:59 del giorno dopo**: un tavolo pagato all'1:30 di notte conta nella serata
del giorno prima, come al bar si ragiona davvero.

In alto scegli il **periodo**: *Serata*, *Settimana*, *Mese*, *Anno* o *Tutto*; con **‹ ›** (o le frecce ← → della tastiera)
vai al periodo prima o dopo, con **Oggi** torni a quello attuale. Il periodo vale per tutte e tre le pagine:

- **Serate**: incasso del periodo, media per tavolo e per serata, serata migliore, e il grafico dell'incasso
  (per ora dentro una serata, per serata in una settimana o un mese, per mese in un anno). Passa col mouse su una colonna
  per vedere l'importo, clicca per aprire quella serata. Sotto, gli **eventi** del periodo e la classifica delle serate migliori.
- **Eventi**: aprendo una singola serata puoi **segnarla come evento** (es. *Concerto live*, *Halloween*) con una nota facoltativa,
  e poi modificarlo o toglierlo. Le serate con un evento sono **in rosso** nel grafico e hanno il nome dell'evento accanto alla data.
- **Prodotti più venduti**: la classifica per pezzi o per incasso, filtrabile per gruppo del menu (Cocktail, Birre…),
  i **meno venduti** e le voci del menu **mai vendute** nel periodo.
- **Tavoli chiusi**: tutti i tavoli divisi per serata, con orari, durata e totale; si cerca per nome del tavolo
  o per prodotto. Cliccando un tavolo vedi cosa ha preso e quando ha pagato; da lì lo puoi anche **eliminare dalla cronologia**
  (per esempio un tavolo segnato per sbaglio).

Gli incassi dei tavoli ancora aperti contano già nelle serate e nei prodotti; nei *Tavoli chiusi* compaiono quando li chiudi.

**Scarica copia** salva tutta la cronologia (tavoli chiusi ed eventi) in un file `.json` dove vuoi, per esempio su una chiavetta:
è il modo per tenerne una copia di sicurezza fuori dal computer del locale.

**Pagamenti separati ed errori**
- Se un tavolo paga separato, ogni **Incassa** è un pagamento a sé: nel dettaglio del tavolo li trovi tutti, con ora e prodotti.
- Nella cronologia finisce solo quello che viene **incassato**. Un prodotto segnato per sbaglio e tolto con **−** prima di pagare
  non conta da nessuna parte, anche a metà dei pagamenti separati.
- Durante *Paga separato* i tasti **−** e **+** scelgono cosa paga quella persona: per correggere l'ordine premi prima **Annulla**.
- Un prodotto già incassato non si può togliere da solo: si può solo eliminare l'intero tavolo dalla cronologia.

<p align="center"><img src="docs/screenshots/pc-cronologia-serate.jpg" width="720" alt="Cronologia: serate"></p>
<p align="center"><img src="docs/screenshots/pc-cronologia-prodotti.jpg" width="720" alt="Cronologia: prodotti più venduti"></p>
<p align="center"><img src="docs/screenshots/pc-cronologia-tavoli.jpg" width="720" alt="Cronologia: tavoli chiusi"></p>
<p align="center"><img src="docs/screenshots/pc-cronologia-dettaglio.jpg" width="720" alt="Dettaglio di un tavolo chiuso"></p>

### 9. Cambiare il menu (titolare / responsabile)
Da **Modifica menu** cambi tutto senza toccare il codice. Le modifiche si salvano **su questo computer** appena premi **Salva**.

- **Cambiare un prezzo**: clicca la voce → scrivi il nuovo prezzo → **Salva**.
- **Aggiungere un prodotto**: **+ Nuova voce** → nome, prezzo, categoria (e se vuoi un'icona e gli ingredienti) → **Salva**.
- **Togliere un prodotto**: aprilo → **Elimina voce** (va cliccato due volte, per sicurezza).
- **Varianti**: le scelte che compaiono quando aggiungi la voce a un tavolo (gusti dello spritz, birra piccola/media,
  panino/piadina/focaccia…), ognuna con il suo prezzo.
- **Categorie**: rinominarle, riordinarle, aggiungerne di nuove.
- **Scarica copia**: salva un file con tutto il menu (backup).
- **Carica copia**: rimette un menu salvato con *Scarica copia*.
- **Ripristina originale**: torna al menu di partenza.

I **tavoli già aperti** mantengono i prezzi con cui sono stati segnati; i nuovi ordini usano il menu nuovo.

<p align="center">
  <img src="docs/screenshots/pc-menu.jpg" width="720" alt="Sezione Menu">
</p>
<p align="center">
  <img src="docs/screenshots/pc-modifica-voce.jpg" width="720" alt="Modifica di una voce">
</p>

### ⌨️ Tasti utili
| Tasto | Cosa fa |
|---|---|
| **N** | Nuovo tavolo (dalla pagina iniziale o da Tavoli) |
| scrivi + **Invio** | Dentro un tavolo: cerca e aggiunge il primo risultato |
| **/** | Torna alla ricerca (in un tavolo o nel Menu) |
| **1** … **9** | Scegli la variante (formato del panino, gusto dello spritz…) |
| **+** / **−** | Zoom in *Visualizza menu* |
| **Ctrl+S** | Salva le pagine nell'editor del menu cartaceo |
| **←** / **→** | Periodo precedente / successivo in *Cronologia* (quando è aperta) |
| **Esc** | Chiude la finestra / svuota la ricerca |

---

## ❓ Domande frequenti

**Serve internet?**
No, mai.

**Ho dimenticato la password della Cronologia.**
Usa la password di riserva del proprietario: apre la Cronologia, e da lì con **Password** ne scegli una nuova.

**Se chiudo l'app o spengo il computer perdo i tavoli?**
No, ogni modifica viene salvata subito nella cartella `dati`.

**Compare «Reef Staff è già aperto».**
L'app si può aprire una volta sola (due finestre si sovrascriverebbero i tavoli): cercala sulla barra delle applicazioni.

**Come aggiorno l'app a una versione nuova?**
Scarica di nuovo lo ZIP e sostituisci solo il file `Reef Staff.exe`. La cartella `dati` resta com'è: i tavoli aperti, la cronologia, gli eventi e la password non si perdono.
Se la versione nuova porta un **menu nuovo**, questo prende il posto di quello modificato dall'app
(prima di aggiornare, se vuoi tenere le tue modifiche, fai **Modifica menu → Scarica copia**).

**Da dove vengono voci e prezzi?**
Dal menu cartaceo del locale: aperitivi, cocktail, birre, vini, distillati, amari, analcolici, cucina e paninoteca.
L'**acqua** non è nel cartaceo: è stata lasciata a 1,50 €, controlla il prezzo.

---

## 🛠️ Per chi gestisce il progetto

L'app è scritta in **Python + Qt** (PySide6, interfaccia in QML) ed è impacchettata in un unico `Reef Staff.exe` con PyInstaller.

| Cartella / file | Cosa contiene |
|---|---|
| `Reef Staff.exe` | L'app pronta da usare (va ricreata dopo ogni modifica al codice) |
| `desktop/main.py` | Avvio della finestra, lettura e scrittura dei file in `dati/` |
| `desktop/menu_carta.py` | Disegna le pagine del menu cartaceo (anteprima, *Visualizza menu* e PDF) |
| `desktop/qml/Main.qml` | Finestra principale: pagine, finestre di dialogo, avvisi, tasti |
| `desktop/qml/Reef/` | Interfaccia: `Store.qml` (dati e logica), `Cronologia.qml` (serate e statistiche), `Carta.qml` (menu cartaceo), `Theme.qml` (colori), una vista per pagina, i componenti |
| `desktop/assets/menu.json` | **Il menu di partenza** (gruppi, categorie, voci, prezzi, varianti) |
| `desktop/assets/menu-carta.json` | **Il menu cartaceo di partenza**: pagine e righe (titoli, voci, prezzi, colonne) |
| `desktop/assets/menu-carta/` | Le parti fisse delle pagine: copertina, chiusura, sfondo con il logo, le due foto |
| `desktop/assets/fonts/` | I caratteri del menu cartaceo, Berkshire Swash e Glacial Indifference (licenza OFL, gratuiti) |
| `desktop/menu-cartaceo.pdf` | Il menu cartaceo originale fatto con Canva, da cui vengono le parti fisse |
| `desktop/assets/img/` | Le foto del locale che scorrono nella pagina iniziale (l'elenco è in `Store.qml`, `bar.foto`) |
| `desktop/assets/` | Logo, icona, carattere Montserrat |
| `desktop/reef.spec`, `desktop/build.ps1` | Come si crea l'eseguibile |
| `docs/` | Le immagini di questo README |

- **Provarla dal codice**: `python desktop\main.py` (serve `pip install -r desktop\requirements.txt`).
  I dati finiscono in `dati/` nella radice della repo, che è esclusa da git.
- **Ricreare l'eseguibile**: da PowerShell, nella radice della repo, `.\desktop\build.ps1`.
  La prima volta crea l'ambiente Python in `..\.venv`. Poi fai il commit del nuovo `Reef Staff.exe`.
- Una categoria con `"scelta": true` (es. *Panini Rock*) mostra un bottone per voce che apre la scelta delle varianti;
  con `"tendina": true` ogni voce si apre a fisarmonica. I `gruppi` decidono l'ordine del menu a tendina dentro un tavolo.
- **Menu cartaceo**: i testi si cambiano dall'app (*Visualizza menu → Modifica pagine*). Per cambiare quello di partenza
  per tutti, salva dall'app e copia `dati/menu-carta.json` su `desktop/assets/menu-carta.json`, poi ricrea l'eseguibile.
  Solo se cambia la grafica di base (sfondo, copertina, foto): `python desktop\menu_pdf.py` (serve `pip install pymupdf`)
  ricrea `desktop/assets/menu-carta/` da `desktop/menu-cartaceo.pdf`.
  Le voci e i prezzi di **Modifica menu** sono a parte, in `desktop/assets/menu.json`.
- Se l'app dà problemi su un computer, guarda `dati/errori.log`.
