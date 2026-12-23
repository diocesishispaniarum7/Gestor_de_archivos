import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

/*
   Estructura común de las ventanas emergentes: cabecera con título y botón
   de cierre, cuerpo desplazable y pie opcional. Así todas las ventanas
   comparten el mismo aspecto sin repetir el mismo código.
*/
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property bool showHeader: true

    signal closeRequested()

    default property alias content: bodyLayout.data
    property alias footer: footerLayout.data

    readonly property bool hasFooter: footerLayout.children.length > 0

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            visible: root.showHeader
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 16
            Layout.topMargin: 18
            Layout.bottomMargin: 12
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.tituloTexto
                    font.pixelSize: 19
                    font.weight: Font.Bold
                    font.letterSpacing: 0.6
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: root.subtitle.length > 0
                    text: root.subtitle
                    color: Theme.textoTenue
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }

            CloseButton {
                onClicked: root.closeRequested()
            }
        }

        Rectangle {
            visible: root.showHeader
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            implicitHeight: 2
            color: Theme.linea
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                id: bodyLayout
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                anchors.topMargin: 16
                anchors.bottomMargin: 16
                spacing: 14
            }
        }

        Rectangle {
            visible: root.hasFooter
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            implicitHeight: 1
            color: Theme.celdaBorde
        }

        ColumnLayout {
            id: footerLayout
            visible: root.hasFooter
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 12
            Layout.bottomMargin: 18
            spacing: 10
        }
    }
}
