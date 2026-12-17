import QtQuick

// Cronologia chiusa: si apre solo con la password del titolare (al primo accesso la si sceglie)
Item {
    id: b
    readonly property bool nuova: !backend.passwordImpostata()
    implicitHeight: box.height + 40

    function invia() {
        const errore = function (m) { err.text = m };
        if (b.nuova && backend.passwordMaestra(p1.text)) {
            // password di riserva: apre senza impostare la password del titolare
        } else if (b.nuova) {
            const m = Cronologia.erroreNuovaPassword(p1.text, p2.text);
            if (m) return errore(m);
            if (!backend.impostaPassword(p1.text)) return errore("Non sono riuscito a salvare la password.");
        } else if (!backend.passwordGiusta(p1.text)) {
            p1.text = "";
            p1.forceActiveFocus();
            return errore("Password sbagliata.");
        }
        Cronologia.aperta = true;
    }
    Component.onCompleted: Qt.callLater(function () { p1.forceActiveFocus() })

    Rectangle {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        width: Math.min(480, b.width)
        height: col.implicitHeight + 64
        radius: Theme.radius
        color: Theme.panel
        border.color: Theme.line
        Column {
            id: col
            x: 32; y: 32
            width: parent.width - 64
            spacing: 12
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "🔒"
                font.family: Theme.emoji
                font.pixelSize: 40
            }
            T {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Cronologia"
                font.pixelSize: 28; font.weight: Font.ExtraBold
                font.capitalization: Font.AllUppercase
            }
            T {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.4
                color: Theme.muted
                bottomPadding: 6
                text: b.nuova ? "Gli incassi sono un dato riservato. Scegli la password del titolare: servirà ogni volta per aprire la Cronologia."
                              : "Riservata al titolare: inserisci la password."
            }
            Campo {
                id: p1
                width: parent.width
                echoMode: TextInput.Password
                placeholderText: b.nuova ? "Nuova password" : "Password"
                onAccepted: if (b.nuova && !backend.passwordMaestra(text)) p2.forceActiveFocus(); else b.invia()
            }
            Campo {
                id: p2
                visible: b.nuova
                width: parent.width
                echoMode: TextInput.Password
                placeholderText: "Ripeti la password"
                onAccepted: b.invia()
            }
            T { id: err; width: parent.width; height: Math.max(20, implicitHeight); color: Theme.redHi; font.pixelSize: 14; wrapMode: Text.Wrap }
            Btn { width: parent.width; tipo: "primary"; text: b.nuova ? "Salva e apri" : "Apri"; onClicked: b.invia() }
        }
    }
}
