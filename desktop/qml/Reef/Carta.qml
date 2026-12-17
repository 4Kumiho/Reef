pragma Singleton
import QtQuick

// Menu cartaceo: le pagine da stampare, disegnate da menu_carta.py.
// «menu» è quello salvato (dati/menu-carta.json, la prima volta quello dell'app: assets/menu-carta.json);
// «bozza» è la copia che si sta modificando: diventa il menu solo con Salva.
// Le immagini delle pagine arrivano da image://carta/<menu|bozza>/<giro>/<pagina>.
QtObject {
    id: c

    property var menu: ({ pagine: [] })
    property var bozza: null
    property bool modificata: false     // la bozza ha modifiche non salvate
    property var scale: []              // bozza: quanto è rimpicciolita ogni pagina per starci (1 = per niente)
    property int giro: 0                // cambia quando le immagini vanno ridisegnate
    property int pagina: 0              // pagina scelta nell'editor
    property var righe: []              // righe della pagina scelta (cambia solo se cambiano le righe, non i testi)

    // tipi di riga, nell'ordine del menu a discesa
    readonly property var tipi: [
        { id: "voce", nome: "Voce con prezzo" },
        { id: "titolo", nome: "Titolo" },
        { id: "sottotitolo", nome: "Sottotitolo" },
        { id: "intestazione", nome: "Nomi dei prezzi" },
        { id: "testo", nome: "Testo" },
        { id: "nota", nome: "Riquadro" },
        { id: "foto", nome: "Foto in fondo" },
        { id: "spazio", nome: "Spazio vuoto" }
    ]
    readonly property var foto: [{ id: "foto-cocktail", nome: "Cocktail" }, { id: "foto-panino", nome: "Panino" }]

    function carica() {
        let d = null;
        try { d = JSON.parse(backend.leggi("menu-carta")) } catch (e) {}
        if (!d || !Array.isArray(d.pagine)) d = JSON.parse(backend.cartaPredefinita());
        menu = d;
        backend.cartaAnteprima("menu", JSON.stringify(menu));
        giro++;
    }
    function url(chiave, i) { return "image://carta/" + chiave + "/" + giro + "/" + i }
    function nomePagina(p) {
        if (!p) return "";
        if (p.immagine) return p.immagine === "chiusura" ? "Chiusura" : "Copertina";
        const t = (p.righe || []).find(function (r) { return r.tipo === "titolo" && r.testo });
        return t ? t.testo : "Pagina";
    }

    /* ---------- Bozza ---------- */
    function modifica() {
        if (!bozza) { bozza = Store.clona(menu); modificata = false; pagina = Math.min(pagina, bozza.pagine.length - 1) }
        aggiorna(false);
    }
    // dopo ogni modifica: ridisegna l'anteprima (le righe si rileggono solo se ne è cambiato il numero o l'ordine)
    function aggiorna(cambiata) {
        if (cambiata !== false) modificata = true;
        pagina = Math.max(0, Math.min(pagina, bozza.pagine.length - 1));
        const p = bozza.pagine[pagina];
        righe = p && p.righe ? p.righe.slice() : [];
        ridisegna.stop();
        scale = JSON.parse(backend.cartaAnteprima("bozza", JSON.stringify(bozza)));
        giro++;
    }
    // testi: si ridisegna poco dopo l'ultimo tasto
    property Timer ridisegna: Timer {
        interval: 350
        onTriggered: { c.scale = JSON.parse(backend.cartaAnteprima("bozza", JSON.stringify(c.bozza))); c.giro++ }
    }
    function scegli(i) { pagina = i; aggiorna(false) }
    function imposta(i, campo, valore) {
        const r = bozza.pagine[pagina].righe[i];
        if (valore === "" || valore === false || valore === null) delete r[campo]; else r[campo] = valore;
        modificata = true;
        ridisegna.restart();
    }
    function impostaPrezzo(i, n, valore) {
        const r = bozza.pagine[pagina].righe[i];
        const p = (r.prezzi || []).slice();
        while (p.length <= n) p.push("");
        p[n] = valore.trim();
        while (p.length && !p[p.length - 1]) p.pop();
        imposta(i, "prezzi", p.length ? p : "");
    }
    function cambiaTipo(i, tipo) {
        const r = bozza.pagine[pagina].righe[i];
        const testo = r.testo || r.nome || "";
        const nuova = { tipo: tipo };
        if (r.col) nuova.col = r.col;
        if (tipo === "voce") { nuova.nome = testo; if (r.prezzi && r.tipo === "voce") nuova.prezzi = r.prezzi }
        else if (tipo === "intestazione") nuova.prezzi = r.tipo === "intestazione" ? r.prezzi : ["", ""];
        else if (tipo === "foto") { nuova.immagine = "foto-cocktail"; delete nuova.col }
        else if (tipo !== "spazio") nuova.testo = testo;
        bozza.pagine[pagina].righe[i] = nuova;
        aggiorna();
    }
    function nuovaRiga(dopo) {
        const rr = bozza.pagine[pagina].righe;
        const prima = rr[dopo];
        const r = { tipo: "voce", nome: "" };
        if (prima && prima.col) r.col = prima.col;
        if (prima && prima.prezzi && prima.tipo === "voce") r.prezzi = prima.prezzi.map(function () { return "" });
        rr.splice(dopo + 1, 0, r);
        aggiorna();
    }
    function togliRiga(i) { bozza.pagine[pagina].righe.splice(i, 1); aggiorna() }
    function spostaRiga(i, n) {
        const rr = bozza.pagine[pagina].righe;
        const j = i + n;
        if (j < 0 || j >= rr.length) return;
        const r = rr.splice(i, 1)[0];
        rr.splice(j, 0, r);
        aggiorna();
    }

    function nuovaPagina() {
        bozza.pagine.splice(pagina + 1, 0, { righe: [{ tipo: "titolo", testo: "Nuova pagina" }, { tipo: "voce", nome: "NOME", prezzi: ["5"] }] });
        pagina++;
        aggiorna();
    }
    function togliPagina() { bozza.pagine.splice(pagina, 1); aggiorna() }
    function spostaPagina(n) {
        const j = pagina + n;
        if (j < 0 || j >= bozza.pagine.length) return;
        const p = bozza.pagine.splice(pagina, 1)[0];
        bozza.pagine.splice(j, 0, p);
        pagina = j;
        aggiorna();
    }

    function salva() {
        bozza.aggiornato = new Date().toISOString();
        if (!backend.scrivi("menu-carta", JSON.stringify(bozza, null, 1))) return false;
        menu = Store.clona(bozza);
        backend.cartaAnteprima("menu", JSON.stringify(menu));
        modificata = false;
        giro++;
        return true;
    }
    function annulla() { bozza = Store.clona(menu); aggiorna(false); modificata = false }
    function originale() { bozza = JSON.parse(backend.cartaPredefinita()); aggiorna() }
    function chiudi() { bozza = null; modificata = false }

    function nomePdf() { return "Menu Reef Cafe " + new Date().toISOString().slice(0, 10) + ".pdf" }
}
