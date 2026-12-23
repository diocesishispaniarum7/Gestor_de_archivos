import QtQuick
import QtQuick.Controls.Basic
import Gestor_de_archivos

Button {
    id: control

    property bool primary: false
    property bool danger: false

    hoverEnabled: true
    implicitHeight: 30
    implicitWidth: Math.max(64, contentText.implicitWidth + 20)
    leftPadding: 9
    rightPadding: 9
    topPadding: 4
    bottomPadding: 4

    contentItem: Text {
        id: contentText
        text: control.text
        color: control.danger ? Theme.peligro
                              : (control.primary ? Theme.primarioTexto : Theme.chipTexto)
        font.pixelSize: 11
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: 8
        color: {
            if (control.primary)
                return control.hovered ? Theme.primarioHover : Theme.primario
            if (control.danger)
                return control.hovered
                        ? Qt.rgba(Theme.peligro.r, Theme.peligro.g, Theme.peligro.b, 0.14)
                        : Theme.celda
            return control.hovered ? Theme.celdaHover : Theme.celda
        }
        border.width: 1.2
        border.color: control.primary ? Theme.primarioBorde
                                      : (control.danger ? Theme.peligro : Theme.celdaBorde)
        Behavior on color { ColorAnimation { duration: 100 } }
    }
}
