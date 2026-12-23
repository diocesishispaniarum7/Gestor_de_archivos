import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Button {
    id: control

    property string subtitle: ""
    property string iconText: ""
    property bool primary: false
    property bool danger: false
    property bool subtle: false
    property int radius: 16

    hoverEnabled: true
    implicitHeight: subtitle.length > 0 ? 62 : 40
    leftPadding: 12
    rightPadding: 12
    topPadding: 8
    bottomPadding: 8
    spacing: 10

    contentItem: RowLayout {
        spacing: control.spacing

        Rectangle {
            visible: control.iconText.length > 0
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: control.subtitle.length > 0 ? 40 : 26
            implicitHeight: control.subtitle.length > 0 ? 40 : 26
            radius: 10
            color: control.primary ? Qt.rgba(1, 1, 1, 0.13)
                                   : (control.danger ? Qt.rgba(Theme.peligro.r, Theme.peligro.g,
                                                              Theme.peligro.b, 0.12)
                                                     : Theme.hoja)
            border.width: 1.5
            border.color: control.primary ? Qt.rgba(1, 1, 1, 0.28)
                                          : (control.danger ? Theme.peligro : Theme.celdaBorde)

            Text {
                anchors.centerIn: parent
                text: control.iconText
                color: control.primary ? Theme.primarioTexto
                                       : (control.danger ? Theme.peligro : Theme.tituloTexto)
                font.pixelSize: control.subtitle.length > 0 ? 19 : 15
                font.bold: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: control.text
                color: control.primary ? Theme.primarioTexto
                                       : (control.danger ? Theme.peligro : Theme.tituloTexto)
                font.pixelSize: control.subtitle.length > 0 ? 14 : 13
                font.weight: Font.Bold
                font.letterSpacing: 0.8
                elide: Text.ElideRight
                horizontalAlignment: control.subtitle.length > 0 ? Text.AlignLeft
                                                                  : Text.AlignHCenter
            }

            Text {
                visible: control.subtitle.length > 0
                Layout.fillWidth: true
                text: control.subtitle
                color: control.primary ? Qt.rgba(1, 1, 1, 0.74) : Theme.textoTenue
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
    }

    background: Rectangle {
        radius: control.radius
        color: {
            if (control.primary)
                return control.hovered ? Theme.primarioHover : Theme.primario
            if (control.danger)
                return control.hovered
                        ? Qt.rgba(Theme.peligro.r, Theme.peligro.g, Theme.peligro.b, 0.16)
                        : Theme.celda
            if (control.subtle)
                return control.hovered ? Theme.celdaHover : "transparent"
            return control.hovered ? Theme.celdaHover : Theme.celda
        }
        border.width: control.subtle ? 0 : 1.5
        border.color: control.primary ? Theme.primarioBorde
                                      : (control.danger ? Theme.peligro
                                                        : (control.hovered ? Theme.celdaHoverBorde
                                                                           : Theme.celdaBorde))
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    scale: control.down ? 0.98 : 1.0
    Behavior on scale { NumberAnimation { duration: 80 } }
}
