import QtQuick
import QtQuick.Dialogs
import QtCore

// Cronologia: tavoli chiusi, serate, prodotti più venduti — con lo stesso periodo per tutte e tre.
// Chiusa con la password del titolare finché non la si apre.
Column {
    id: v
    spacing: 0
    Component.onCompleted: Cronologia.carica()

    function focusRicerca() { if (pagina.item && pagina.item.focusRicerca) pagina.item.focusRicerca() }
    function cambiaPassword() {
        Ui.chiedi({
            titolo: "Cambia password", ok: "Salva",
            campi: [{ name: "p1", label: "Nuova password", password: true }, { name: "p2", label: "Ripeti la nuova password", password: true }],
            valida: function (x) { return Cronologia.erroreNuovaPassword(x.p1, x.p2) }
        }, function (x) { Ui.toast(backend.impostaPassword(x.p1) ? "Password cambiata" : "Non sono riuscito a salvare la password") });
    }
    function scaricaCopia() {
        const doc = StandardPaths.writableLocation(StandardPaths.DocumentsLocation);
        salvaFile.currentFolder = doc;
        salvaFile.selectedFile = doc + "/" + Cronologia.nomeEsportazione();
        salvaFile.open();
    }

    TitoloPagina {
        width: v.width
        titolo: "Cronologia"
        sub: "le serate vanno dalle " + Cronologia.oraCambio + ":00 alle " + (Cronologia.oraCambio - 1) + ":59 del giorno dopo"
    }

    Loader {
        width: v.width
        height: item ? item.implicitHeight : 0
        active: !Cronologia.aperta
        sourceComponent: CronoBlocco {}
    }

    // le tre pagine e, a destra, copia, password e blocco
    Item {
        visible: Cronologia.aperta
        width: v.width
        height: 48 + 18
        Row {
            anchors.right: parent.right
            spacing: 8
            Btn { small: true; implicitHeight: 48; text: "Scarica copia"; onClicked: v.scaricaCopia() }
            Btn { small: true; implicitHeight: 48; text: "Password"; onClicked: v.cambiaPassword() }
            Btn { small: true; implicitHeight: 48; text: "Blocca"; onClicked: Cronologia.blocca() }
        }
        Row {
            spacing: 8
            Repeater {
                model: [{ id: "serate", t: "Serate" }, { id: "prodotti", t: "Prodotti più venduti" }, { id: "tavoli", t: "Tavoli chiusi" }]
                Rectangle {
                    readonly property bool on: Cronologia.pagina === modelData.id
                    width: et.implicitWidth + 44; height: 48; radius: 10
                    color: on ? Theme.cream : ma.containsMouse ? Theme.panel2 : "transparent"
                    border.color: on ? Theme.cream : Theme.line2
                    Caps {
                        id: et
                        anchors.centerIn: parent
                        text: modelData.t
                        dimensione: 12; spaziatura: 0.12
                        color: parent.on ? Theme.night : Theme.white
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Cronologia.pagina = modelData.id }
                }
            }
        }
    }

    // periodo: tipo + frecce
    Item {
        visible: Cronologia.aperta
        width: v.width
        height: 48
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Repeater {
                model: [{ id: "serata", t: "Serata" }, { id: "settimana", t: "Settimana" }, { id: "mese", t: "Mese" }, { id: "anno", t: "Anno" }, { id: "tutto", t: "Tutto" }]
                Chip { text: modelData.t; on: Cronologia.tipo === modelData.id; onClicked: Cronologia.imposta(modelData.id) }
            }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 8
            Btn { text: "‹"; dimensione: 18; implicitWidth: 48; enabled: Cronologia.puoIndietro(); onClicked: Cronologia.sposta(-1) }
            Rectangle {
                width: Math.max(300, periodo.implicitWidth + 32); height: 48; radius: 10
                color: Theme.panel; border.color: Theme.line
                T {
                    id: periodo
                    anchors.centerIn: parent
                    text: { Cronologia.rev; return Cronologia.etichetta() }
                    font.pixelSize: 16; font.weight: Font.Bold
                }
            }
            Btn { text: "›"; dimensione: 18; implicitWidth: 48; enabled: { Cronologia.rif; Cronologia.tipo; return Cronologia.puoAvanti() } onClicked: Cronologia.sposta(1) }
            Btn {
                text: "Oggi"; small: true; implicitHeight: 48
                enabled: Cronologia.tipo !== "tutto"
                onClicked: Cronologia.rif = Date.now()
            }
        }
    }
    Item { width: 1; height: 20; visible: Cronologia.aperta }

    Loader {
        id: pagina
        width: v.width
        active: Cronologia.aperta
        sourceComponent: Cronologia.pagina === "tavoli" ? cTavoli : Cronologia.pagina === "prodotti" ? cProdotti : cSerate
    }
    Component { id: cSerate; CronoSerate {} }
    Component { id: cProdotti; CronoProdotti {} }
    Component { id: cTavoli; CronoTavoli {} }

    // copia di tavoli chiusi ed eventi in un file .json, dove sceglie il titolare (es. una chiavetta)
    FileDialog {
        id: salvaFile
        title: "Scarica copia della cronologia"
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        nameFilters: ["Cronologia Reef (*.json)"]
        onAccepted: {
            if (backend.esporta(selectedFile.toString(), Cronologia.testoEsportazione())) Ui.toast("Copia della cronologia salvata");
            else Ui.messaggio("Errore", "Non sono riuscito a salvare il file.");
        }
    }
}
