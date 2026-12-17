import QtQuick
import QtQuick.Window
import QtQuick.Dialogs
import QtCore

// Modifica del menu cartaceo: a sinistra le righe della pagina scelta, a destra l'anteprima dal vivo.
// Le modifiche restano in una bozza finché non si preme Salva (Ctrl+S).
Item {
    id: v
    property real scrollY: 0        // scorrimento della pagina (per tenere ferma l'anteprima)
    property real viewTop: 0        // posizione di questa vista nella pagina
    property real altezzaFinestra: 900

    readonly property var paginaScelta: { Carta.giro; return Carta.bozza ? Carta.bozza.pagine[Carta.pagina] : null }
    readonly property bool fissa: !!(paginaScelta && paginaScelta.immagine)
    readonly property real larghezzaAnteprima: Math.min(480, Math.max(340, (v.width - 24) * 0.36))
    readonly property real scala: Carta.scale[Carta.pagina] || 1

    implicitHeight: corpo.y + Math.max(editor.implicitHeight, anteprima.height) + 24

    Component.onCompleted: Carta.modifica()
    function focusRicerca() {}

    function salva() {
        if (!Carta.modificata) return;
        if (Carta.salva()) Ui.toast("Menu cartaceo salvato");
        else Ui.messaggio("Errore", "Non sono riuscito a salvare il menu cartaceo.");
    }
    function scaricaPdf() {
        const doc = StandardPaths.writableLocation(StandardPaths.DocumentsLocation);
        salvaPdf.currentFolder = doc;
        salvaPdf.selectedFile = doc + "/" + Carta.nomePdf();
        salvaPdf.open();
    }

    TitoloPagina {
        id: titolo
        width: v.width
        titolo: "Menu cartaceo"
        sub: Carta.modificata ? "modifiche non salvate" : "tutto salvato"
    }
    Row {
        anchors { right: parent.right; top: parent.top; topMargin: 4 }
        spacing: 8
        Btn { text: "‹ Visualizza menu"; onClicked: Store.vai("pdf") }
        Btn {
            text: "Annulla modifiche"; enabled: Carta.modificata
            onClicked: Ui.conferma({ titolo: "Annullare le modifiche?", testo: "Le pagine tornano come erano all'ultimo salvataggio.", ok: "Annulla modifiche", pericolo: true },
                                   function () { Carta.annulla(); Ui.toast("Modifiche annullate") })
        }
        Btn {
            text: "Menu originale"
            onClicked: Ui.conferma({ titolo: "Tornare al menu originale?", testo: "Rimette le pagine del menu cartaceo com'erano nell'app. Diventa definitivo solo quando premi <b>Salva</b>.", ok: "Torna all'originale", pericolo: true },
                                   function () { Carta.originale(); Ui.toast("Menu originale: premi Salva per tenerlo") })
        }
        Btn { text: "Scarica PDF"; onClicked: v.scaricaPdf() }
        Btn { tipo: "primary"; text: "Salva"; kbd: "Ctrl+S"; enabled: Carta.modificata; onClicked: v.salva() }
    }

    // pagine
    Flow {
        id: schede
        y: titolo.height
        width: v.width
        spacing: 8
        Repeater {
            model: { Carta.giro; return Carta.bozza ? Carta.bozza.pagine : [] }
            Chip {
                text: (index + 1) + " · " + Carta.nomePagina(modelData)
                on: Carta.pagina === index
                onClicked: Carta.scegli(index)
            }
        }
    }

    Item {
        id: corpo
        y: schede.y + schede.height + 20
        width: v.width

        Column {
            id: editor
            width: v.width - v.larghezzaAnteprima - 24
            spacing: 10

            // azioni sulla pagina
            Flow {
                width: parent.width
                spacing: 8
                bottomPadding: 4
                Btn { small: true; text: "+ Nuova pagina"; onClicked: Carta.nuovaPagina() }
                Btn { small: true; text: "‹ Sposta prima"; enabled: Carta.pagina > 0; onClicked: Carta.spostaPagina(-1) }
                Btn { small: true; text: "Sposta dopo ›"; enabled: !!Carta.bozza && Carta.pagina < Carta.bozza.pagine.length - 1; onClicked: Carta.spostaPagina(1) }
                Btn {
                    small: true; tipo: "danger"; text: "Elimina pagina"
                    enabled: !!Carta.bozza && Carta.bozza.pagine.length > 1
                    onClicked: Ui.conferma({ titolo: "Eliminare la pagina?", testo: "Toglie la pagina <b>" + Store.esc(Carta.nomePagina(v.paginaScelta)) + "</b> dal menu cartaceo.", ok: "Elimina", pericolo: true },
                                           function () { Carta.togliPagina() })
                }
            }

            Vuoto {
                visible: v.fissa
                width: parent.width
                margine: 40
                testo: "Questa pagina è una foto fissa del menu (" + Carta.nomePagina(v.paginaScelta).toLowerCase() + "):<br>si può spostare o eliminare, ma non modificare."
            }

            Repeater {
                model: v.fissa ? [] : Carta.righe
                RigaCarta {
                    width: editor.width
                    indice: index
                    riga: modelData
                    quante: Carta.righe.length
                }
            }
            Btn { visible: !v.fissa; text: "+ Aggiungi riga"; onClicked: Carta.nuovaRiga(Carta.righe.length - 1) }

            T {
                visible: !v.fissa
                width: parent.width
                topPadding: 8
                wrapMode: Text.WordWrap
                color: Theme.muted; font.pixelSize: 13; lineHeight: 1.4
                text: "Le righe <b>Sinistra</b> e <b>Destra</b> una dopo l'altra formano due colonne con la linea in mezzo; "
                    + "una riga a <b>tutta larghezza</b> le chiude. Se il testo non ci sta, la pagina si rimpicciolisce da sola."
                textFormat: Text.StyledText
            }
        }

        // anteprima della pagina, ferma mentre si scorre
        Rectangle {
            id: anteprima
            x: v.width - width
            y: Math.max(0, Math.min(v.scrollY + Theme.topH + 16 - v.viewTop - corpo.y, editor.implicitHeight - height))
            width: v.larghezzaAnteprima
            height: colA.implicitHeight + 24
            radius: Theme.radius
            color: Theme.panel
            border.color: Theme.line
            Column {
                id: colA
                x: 12; y: 12
                width: parent.width - 24
                spacing: 10
                Item {
                    width: parent.width
                    height: Math.round(width * 842.25 / 595.5)
                    // due immagini: la nuova si carica dietro quella vecchia, così non lampeggia
                    property bool usaA: true
                    Image {
                        id: imgA
                        anchors.fill: parent
                        visible: parent.usaA
                        asynchronous: true; cache: false; smooth: true; mipmap: true
                        sourceSize.width: Math.round(width * Screen.devicePixelRatio)
                        onStatusChanged: if (status === Image.Ready && !parent.usaA) parent.usaA = true
                    }
                    Image {
                        id: imgB
                        anchors.fill: parent
                        visible: !parent.usaA
                        asynchronous: true; cache: false; smooth: true; mipmap: true
                        sourceSize.width: Math.round(width * Screen.devicePixelRatio)
                        onStatusChanged: if (status === Image.Ready && parent.usaA) parent.usaA = false
                    }
                    readonly property string sorgente: Carta.bozza ? Carta.url("bozza", Carta.pagina) : ""
                    onSorgenteChanged: { if (usaA) imgB.source = sorgente; else imgA.source = sorgente }
                    Component.onCompleted: imgA.source = sorgente
                }
                T {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 13
                    color: v.scala <= 0.56 ? Theme.redHi : Theme.muted
                    text: v.fissa ? "Pagina " + (Carta.pagina + 1) + " · foto fissa"
                        : v.scala >= 1 ? "Pagina " + (Carta.pagina + 1) + " · il testo ci sta alla grandezza normale"
                        : v.scala <= 0.56 ? "Pagina " + (Carta.pagina + 1) + " · troppo piena: togli qualche riga o spostala su un'altra pagina"
                        : "Pagina " + (Carta.pagina + 1) + " · testo rimpicciolito al " + Math.round(v.scala * 100) + "% per starci"
                }
            }
        }
    }

    FileDialog {
        id: salvaPdf
        title: "Scarica il menu in PDF"
        fileMode: FileDialog.SaveFile
        defaultSuffix: "pdf"
        nameFilters: ["PDF (*.pdf)"]
        onAccepted: {
            if (backend.cartaPdf(selectedFile.toString(), JSON.stringify(Carta.bozza))) Ui.toast("PDF del menu salvato");
            else Ui.messaggio("Errore", "Non sono riuscito a salvare il PDF. Se è aperto in un altro programma, chiudilo e riprova.");
        }
    }
}
