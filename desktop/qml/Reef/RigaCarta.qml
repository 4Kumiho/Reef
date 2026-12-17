import QtQuick
import QtQuick.Layouts

// Una riga di una pagina del menu cartaceo, nell'editor: tipo, colonna, testi e prezzi.
// I testi si scrivono direttamente nella bozza (Carta.imposta); l'anteprima si ridisegna da sola.
Rectangle {
    id: r
    property int indice: 0
    property var riga: ({})
    property int quante: 1
    readonly property string tipo: riga.tipo || "voce"

    // stato dei pulsanti a pillola (la bozza non avvisa quando cambia un campo)
    property string col: riga.col || "intera"
    property bool grande: !!riga.grande
    property string stile: riga.stile || "corsivo"
    property string colore: riga.colore || "bianco"
    property string immagine: riga.immagine || "foto-cocktail"

    implicitHeight: col1.implicitHeight + 28
    radius: Theme.radius
    color: Theme.panel
    border.color: Theme.line

    component Piccolo: Campo {
        font.pixelSize: 15
        padding: 10
        Layout.fillWidth: true
    }

    Column {
        id: col1
        x: 14; y: 14
        width: r.width - 28
        spacing: 10

        RowLayout {
            width: parent.width
            spacing: 8
            Scelta {
                Layout.preferredWidth: 220
                implicitHeight: 42
                font.pixelSize: 15
                model: Carta.tipi
                textRole: "nome"
                currentIndex: Math.max(0, Carta.tipi.findIndex(function (t) { return t.id === r.tipo }))
                onActivated: function (i) { if (Carta.tipi[i].id !== r.tipo) Carta.cambiaTipo(r.indice, Carta.tipi[i].id) }
            }
            Row {
                visible: r.tipo !== "foto"
                spacing: 6
                Repeater {
                    model: [{ id: "intera", t: "Tutta larghezza" }, { id: "sx", t: "Sinistra" }, { id: "dx", t: "Destra" }]
                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.t
                        on: r.col === modelData.id
                        onClicked: { r.col = modelData.id; Carta.imposta(r.indice, "col", modelData.id === "intera" ? "" : modelData.id) }
                    }
                }
            }
            Item { Layout.fillWidth: true }
            IconaBtn { implicitHeight: 42; text: "↑"; enabled: r.indice > 0; onClicked: Carta.spostaRiga(r.indice, -1) }
            IconaBtn { implicitHeight: 42; text: "↓"; enabled: r.indice < r.quante - 1; onClicked: Carta.spostaRiga(r.indice, 1) }
            IconaBtn { implicitHeight: 42; text: "+"; onClicked: Carta.nuovaRiga(r.indice) }
            IconaBtn { implicitHeight: 42; text: "✕"; onClicked: Carta.togliRiga(r.indice) }
        }

        // voce: nome e prezzi, sotto la descrizione
        RowLayout {
            visible: r.tipo === "voce"
            width: parent.width
            spacing: 8
            Piccolo {
                text: r.riga.nome || ""
                placeholderText: "Nome (es. SPRITZ)"
                onTextEdited: Carta.imposta(r.indice, "nome", text)
            }
            Repeater {
                model: 3
                Piccolo {
                    Layout.fillWidth: false
                    Layout.preferredWidth: 82
                    text: (r.riga.prezzi || [])[index] || ""
                    placeholderText: index === 0 ? "€" : "€ " + (index + 1)
                    decimale: true
                    onTextEdited: Carta.impostaPrezzo(r.indice, index, text)
                }
            }
            Chip { text: "Grande"; on: r.grande; onClicked: { r.grande = !r.grande; Carta.imposta(r.indice, "grande", r.grande) } }
        }
        Piccolo {
            visible: r.tipo === "voce"
            width: parent.width
            text: r.riga.descrizione || ""
            placeholderText: "Descrizione (facoltativa, es. Aperol, Prosecco, Soda)"
            onTextEdited: Carta.imposta(r.indice, "descrizione", text)
        }

        // titoli, testi e riquadri
        RowLayout {
            visible: r.tipo === "titolo" || r.tipo === "sottotitolo" || r.tipo === "testo" || r.tipo === "nota"
            width: parent.width
            spacing: 8
            Piccolo {
                text: r.riga.testo || ""
                placeholderText: r.tipo === "titolo" ? "Titolo (es. Aperitivi)" : r.tipo === "sottotitolo" ? "Sottotitolo (es. alla Spina)" : "Testo"
                onTextEdited: Carta.imposta(r.indice, "testo", text)
            }
            Chip { visible: r.tipo === "titolo"; text: "Grande"; on: r.grande; onClicked: { r.grande = !r.grande; Carta.imposta(r.indice, "grande", r.grande) } }
            Repeater {
                model: r.tipo === "testo" ? [{ id: "corsivo", t: "Corsivo rosso" }, { id: "piccolo", t: "Piccolo nero" }] : []
                Chip { text: modelData.t; on: r.stile === modelData.id; onClicked: { r.stile = modelData.id; Carta.imposta(r.indice, "stile", modelData.id) } }
            }
            Repeater {
                model: r.tipo === "nota" ? [{ id: "bianco", t: "Scritta bianca" }, { id: "rosso", t: "Scritta rossa" }] : []
                Chip { text: modelData.t; on: r.colore === modelData.id; onClicked: { r.colore = modelData.id; Carta.imposta(r.indice, "colore", modelData.id) } }
            }
        }

        // nomi sopra le colonne dei prezzi
        RowLayout {
            visible: r.tipo === "intestazione"
            width: parent.width
            spacing: 8
            Repeater {
                model: 3
                Piccolo {
                    text: (r.riga.prezzi || [])[index] || ""
                    placeholderText: ["es. PICCOLA", "es. MEDIA", "(terza colonna)"][index]
                    onTextEdited: Carta.impostaPrezzo(r.indice, index, text)
                }
            }
        }

        Row {
            visible: r.tipo === "foto"
            spacing: 8
            T { anchors.verticalCenter: parent.verticalCenter; text: "Foto in fondo alla pagina:"; color: Theme.muted }
            Repeater {
                model: Carta.foto
                Chip { text: modelData.nome; on: r.immagine === modelData.id; onClicked: { r.immagine = modelData.id; Carta.imposta(r.indice, "immagine", modelData.id) } }
            }
        }
        T { visible: r.tipo === "spazio"; text: "Uno spazio vuoto tra la riga sopra e quella sotto."; color: Theme.muted }
    }
}
