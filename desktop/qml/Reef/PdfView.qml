import QtQuick
import QtQuick.Window
import QtQuick.Dialogs
import QtCore

// «Visualizza menu»: le pagine del menu cartaceo, una sotto l'altra, con lo zoom.
// Da qui si va a modificarle e si scarica il PDF da stampare.
Column {
    id: v
    spacing: 0

    readonly property var pagine: Carta.menu.pagine || []
    readonly property var livelli: [0.5, 0.65, 0.8, 1, 1.25, 1.5]
    // larghezza di una pagina: 820 px al 100%, mai più larga dello spazio disponibile
    readonly property real larghezzaPagina: Math.min(v.width, 820 * livelli[Store.zoomMenu])

    function zoom(passo) { Store.zoomMenu = Math.max(0, Math.min(livelli.length - 1, Store.zoomMenu + passo)) }
    function focusRicerca() {}
    function scaricaPdf() {
        const doc = StandardPaths.writableLocation(StandardPaths.DocumentsLocation);
        salvaPdf.currentFolder = doc;
        salvaPdf.selectedFile = doc + "/" + Carta.nomePdf();
        salvaPdf.open();
    }

    Item {
        width: v.width
        height: titolo.implicitHeight
        TitoloPagina {
            id: titolo
            width: parent.width
            titolo: "Menu del locale"
            sub: v.pagine.length + " pagine"
        }
        Row {
            anchors { right: parent.right; top: parent.top; topMargin: 4 }
            spacing: 8
            Btn { text: "Scarica PDF"; onClicked: v.scaricaPdf() }
            Btn { tipo: "primary"; text: "Modifica pagine"; onClicked: Store.vai("carta") }
            Item { width: 8; height: 1 }
            Btn { text: "−"; dimensione: 16; implicitWidth: 48; enabled: Store.zoomMenu > 0; onClicked: v.zoom(-1) }
            Rectangle {
                width: 84; height: 48; radius: 10
                color: "transparent"; border.color: Theme.line
                T { anchors.centerIn: parent; text: Math.round(v.livelli[Store.zoomMenu] * 100) + "%"; font.weight: Font.Bold }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Store.zoomMenu = 3 }
            }
            Btn { text: "+"; dimensione: 16; implicitWidth: 48; enabled: Store.zoomMenu < v.livelli.length - 1; onClicked: v.zoom(1) }
        }
    }

    // modifiche lasciate a metà nell'editor
    Rectangle {
        visible: Carta.modificata
        width: v.width
        height: 64
        radius: Theme.radius
        color: Theme.creamSoft
        border.color: Theme.creamLine
        T {
            anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
            text: "Ci sono modifiche alle pagine non ancora salvate: qui vedi il menu salvato."
            color: Theme.white
        }
        Btn {
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            small: true; text: "Continua a modificare"
            onClicked: Store.vai("carta")
        }
    }
    Item { width: 1; height: Carta.modificata ? 20 : 0 }

    Column {
        width: v.width
        spacing: 24
        Repeater {
            model: v.pagine.length
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: v.larghezzaPagina + 2
                height: Math.round(v.larghezzaPagina * 842.25 / 595.5) + 2
                radius: 6
                color: Theme.panel
                border.color: Theme.line2
                Image {
                    anchors { fill: parent; margins: 1 }
                    source: Carta.url("menu", index)
                    sourceSize.width: Math.round(v.larghezzaPagina * Screen.devicePixelRatio)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: false
                    smooth: true
                    mipmap: true
                }
            }
        }
    }
    Item { width: 1; height: 24 }

    FileDialog {
        id: salvaPdf
        title: "Scarica il menu in PDF"
        fileMode: FileDialog.SaveFile
        defaultSuffix: "pdf"
        nameFilters: ["PDF (*.pdf)"]
        onAccepted: {
            if (backend.cartaPdf(selectedFile.toString(), JSON.stringify(Carta.menu))) Ui.toast("PDF del menu salvato");
            else Ui.messaggio("Errore", "Non sono riuscito a salvare il PDF. Se è aperto in un altro programma, chiudilo e riprova.");
        }
    }
}
