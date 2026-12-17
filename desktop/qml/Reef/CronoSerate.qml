import QtQuick

// Cronologia → Serate: quanto si è incassato, con la serie nel tempo e la classifica delle serate.
// Una serata si può segnare come evento (nome e nota): nel grafico è in rosso.
Column {
    id: v
    spacing: 16
    readonly property var dati: { Cronologia.rev; Store.rev; Cronologia.tipo; Cronologia.rif; return Cronologia.riepilogo() }
    readonly property var serie: { Cronologia.rev; Store.rev; Cronologia.tipo; Cronologia.rif; return Cronologia.serie() }
    readonly property var classifica: { Cronologia.rev; Store.rev; Cronologia.tipo; Cronologia.rif; return Cronologia.tipo === "serata" ? [] : Cronologia.classificaSerate() }
    // vista Serata: la serata e il suo evento; altre viste: le serate con un evento nel periodo
    readonly property int serata: { Cronologia.tipo; Cronologia.rif; return Cronologia.chiave(Cronologia.intervallo().da) }
    readonly property var evento: { Cronologia.rev; return Cronologia.tipo === "serata" ? Cronologia.eventoDi(v.serata) : null }
    readonly property var eventi: { Cronologia.rev; Cronologia.tipo; Cronologia.rif; return Cronologia.tipo === "serata" ? [] : Cronologia.eventiPeriodo() }
    readonly property bool barreEvento: v.serie.barre.some(function (b) { return b.evento })

    function modificaEvento(k) {
        const ev = Cronologia.eventoDi(k);
        Ui.chiedi({
            titolo: ev ? "Modifica evento" : "Segna come evento", ok: "Salva",
            campi: [
                { name: "nome", label: "Nome dell'evento", value: ev ? ev.nome : "", placeholder: "Es. Concerto live, Halloween, Compleanno…" },
                { name: "nota", label: "Nota (facoltativa)", value: ev ? ev.nota || "" : "", placeholder: "Es. band tributo, 80 persone" }
            ],
            valida: function (x) { return x.nome.trim() ? "" : "Scrivi il nome dell'evento." }
        }, function (x) {
            if (Cronologia.salvaEvento(k, { nome: x.nome.trim(), nota: x.nota.trim() })) Ui.toast("Evento salvato");
            else Ui.messaggio("Errore", "Non sono riuscito a salvare l'evento.");
        });
    }
    function togliEvento(k) {
        const ev = Cronologia.eventoDi(k);
        if (!ev) return;
        Ui.conferma({ titolo: "Togliere l'evento?", testo: "La serata resta, toglie solo l'evento «" + Store.esc(ev.nome) + "».", ok: "Togli", pericolo: true }, function () {
            if (Cronologia.salvaEvento(k, null)) Ui.toast("Evento tolto");
            else Ui.messaggio("Errore", "Non sono riuscito a togliere l'evento.");
        });
    }

    // evento della serata (solo nella vista Serata)
    Rectangle {
        visible: Cronologia.tipo === "serata"
        width: v.width
        height: Math.max(rigaEv.implicitHeight, testoEv.implicitHeight) + 40
        radius: Theme.radius
        color: v.evento ? Theme.redSoft : Theme.panel
        border.color: v.evento ? Theme.redLine : Theme.line
        Column {
            id: testoEv
            anchors { left: parent.left; leftMargin: 20; right: rigaEv.left; rightMargin: 20; verticalCenter: parent.verticalCenter }
            spacing: 4
            Caps { visible: !!v.evento; text: "Evento"; dimensione: 12; color: Theme.redHi }
            T {
                width: parent.width
                text: v.evento ? v.evento.nome : "Questa serata era un evento del locale?"
                font.pixelSize: v.evento ? 24 : 16; font.weight: v.evento ? Font.ExtraBold : Font.DemiBold
                color: v.evento ? Theme.white : Theme.muted
                wrapMode: Text.Wrap
            }
            T { width: parent.width; visible: !!v.evento && !!v.evento.nota; text: v.evento ? v.evento.nota || "" : ""; color: Theme.muted; wrapMode: Text.Wrap }
        }
        Row {
            id: rigaEv
            anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            spacing: 8
            Btn { visible: !v.evento; small: true; text: "Segna come evento"; onClicked: v.modificaEvento(v.serata) }
            Btn { visible: !!v.evento; small: true; text: "Modifica"; onClicked: v.modificaEvento(v.serata) }
            Btn { visible: !!v.evento; small: true; tipo: "danger"; text: "Togli"; onClicked: v.togliEvento(v.serata) }
        }
    }

    AutoGrid {
        width: v.width
        minimo: 300; spazio: 12
        Riquadro { principale: true; etichetta: "Incasso"; valore: Store.euro(v.dati.cent); nota: v.dati.tavoli + " " + Store.plurale(v.dati.tavoli, "tavolo", "tavoli") }
        Riquadro { etichetta: "Media per tavolo"; valore: v.dati.tavoli ? Store.euro(v.dati.mediaTavolo) : "—" }
        Riquadro {
            visible: Cronologia.tipo !== "serata"
            etichetta: "Media per serata"
            valore: v.dati.serate ? Store.euro(v.dati.mediaSerata) : "—"
            nota: v.dati.serate + " " + Store.plurale(v.dati.serate, "serata", "serate") + " con incassi"
        }
        Riquadro {
            visible: Cronologia.tipo !== "serata"
            etichetta: "Serata migliore"
            valore: v.dati.migliore ? Store.euro(v.dati.migliore.cent) : "—"
            nota: v.dati.migliore ? Cronologia.etichettaSerata(v.dati.migliore.k) : ""
        }
        Riquadro {
            visible: Cronologia.tipo === "serata"
            etichetta: "Ora di punta"
            valore: v.dati.punta ? (v.dati.punta.h < 10 ? "0" : "") + v.dati.punta.h + ":00" : "—"
            nota: v.dati.punta ? Store.euro(v.dati.punta.cent) + " incassati" : ""
        }
    }

    // grafico
    Rectangle {
        width: v.width
        height: colG.implicitHeight + 40
        radius: Theme.radius
        color: Theme.panel
        border.color: Theme.line
        Column {
            id: colG
            x: 20; y: 20
            width: parent.width - 40
            spacing: 14
            Item {
                width: parent.width; height: tg.implicitHeight
                Caps { id: tg; text: v.serie.titolo; dimensione: 12 }
                T {
                    anchors { right: parent.right; verticalCenter: tg.verticalCenter }
                    visible: Cronologia.tipo === "settimana" || Cronologia.tipo === "mese"
                    text: "Clicca una colonna per vedere quella serata" + (v.barreEvento ? " · in rosso le serate con un evento" : "")
                    font.pixelSize: 12; color: Theme.muted
                }
            }
            GraficoBarre {
                width: parent.width
                height: 300
                barre: v.serie.barre
                cliccabile: Cronologia.tipo === "settimana" || Cronologia.tipo === "mese"
                onScelta: function (i) { Cronologia.apriSerata(v.serie.barre[i].serata) }
            }
            Vuoto { width: parent.width; visible: v.dati.cent === 0; margine: 4; testo: "Nessun incasso in questo periodo." }
        }
    }

    // eventi del periodo
    Rectangle {
        visible: v.eventi.length > 0
        width: v.width
        height: colE.implicitHeight + 40
        radius: Theme.radius
        color: Theme.panel
        border.color: Theme.line
        Column {
            id: colE
            x: 20; y: 20
            width: parent.width - 40
            spacing: 4
            Caps { text: "Eventi · " + v.eventi.length; dimensione: 12; bottomPadding: 10 }
            Repeater {
                model: v.eventi
                Rectangle {
                    readonly property var incasso: { Cronologia.rev; Store.rev; return v.classifica.find(function (x) { return x.k === modelData }) || null }
                    width: colE.width; height: 52; radius: 8
                    color: maE.containsMouse ? Theme.panel2 : "transparent"
                    Rectangle { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; radius: 5; color: Theme.redHi }
                    T {
                        x: 36; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 36 - 160
                        text: Cronologia.etichettaSerata(modelData)
                        font.weight: Font.Bold; elide: Text.ElideRight
                    }
                    T {
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: parent.incasso ? Store.euro(parent.incasso.cent) : Store.euro(0)
                        font.weight: Font.Bold
                    }
                    MouseArea { id: maE; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Cronologia.apriSerata(modelData) }
                }
            }
        }
    }

    // classifica delle serate
    Rectangle {
        visible: v.classifica.length > 0
        width: v.width
        height: colC.implicitHeight + 40
        radius: Theme.radius
        color: Theme.panel
        border.color: Theme.line
        Column {
            id: colC
            x: 20; y: 20
            width: parent.width - 40
            spacing: 4
            Caps { text: "Serate migliori"; dimensione: 12; bottomPadding: 10 }
            Repeater {
                model: v.classifica.slice(0, 10)
                Rectangle {
                    width: colC.width; height: 52; radius: 8
                    color: ma.containsMouse ? Theme.panel2 : "transparent"
                    T { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 28; text: index + 1; color: Theme.muted; font.weight: Font.Bold }
                    T {
                        x: 48; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.38
                        text: Cronologia.etichettaSerata(modelData.k)
                        font.weight: Font.Bold; elide: Text.ElideRight
                    }
                    T {
                        x: 48 + parent.width * 0.38 + 12; anchors.verticalCenter: parent.verticalCenter
                        text: modelData.tavoli + " " + Store.plurale(modelData.tavoli, "tavolo", "tavoli")
                        color: Theme.muted; font.pixelSize: 13
                    }
                    Rectangle {
                        x: parent.width * 0.62; anchors.verticalCenter: parent.verticalCenter
                        width: (parent.width * 0.38 - 130) * modelData.cent / v.classifica[0].cent
                        height: 10; radius: 3
                        color: Theme.cream
                    }
                    T {
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: Store.euro(modelData.cent)
                        font.weight: Font.Bold
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Cronologia.apriSerata(modelData.k) }
                }
            }
        }
    }

    // nella singola serata: scorciatoia ai tavoli
    Btn {
        visible: Cronologia.tipo === "serata" && v.dati.tavoli > 0
        text: "Vedi i tavoli di questa serata"
        onClicked: Cronologia.pagina = "tavoli"
    }
}
