import QtQuick
import QtQuick.Layouts
import Gestor_de_archivos

ColumnLayout {
    id: block

    property string title: ""
    property var items: []

    Layout.fillWidth: true
    spacing: 8

    Text {
        Layout.fillWidth: true
        text: block.title
        color: Theme.tituloTexto
        font.pixelSize: 16
        font.weight: Font.Bold
        font.letterSpacing: 0.3
        wrapMode: Text.WordWrap
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    Repeater {
        model: block.items

        delegate: RowLayout {
            required property string modelData
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 9

            Rectangle {
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 6
                implicitWidth: 6
                implicitHeight: 6
                radius: 3
                color: Theme.tituloTexto
            }

            Text {
                Layout.fillWidth: true
                text: modelData
                color: Theme.textoSuave
                font.pixelSize: 13
                lineHeight: 1.25
                wrapMode: Text.WordWrap
            }
        }
    }
}
