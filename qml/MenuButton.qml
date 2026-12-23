import QtQuick
import QtQuick.Controls.Basic
import Gestor_de_archivos

Button {
    id: control

    property bool active: false
    property bool compact: false

    hoverEnabled: true
    implicitHeight: compact ? 32 : 38
    leftPadding: 12
    rightPadding: 12
    topPadding: 6
    bottomPadding: 6

    contentItem: Text {
        text: control.text
        color: control.active ? Theme.primarioTexto
                              : (control.hovered ? Theme.tituloTexto : Theme.textoSuave)
        font.pixelSize: control.compact ? 11 : 12
        font.weight: Font.Bold
        font.letterSpacing: 0.8
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: 20
        color: control.active ? Theme.primario
                              : (control.hovered ? Theme.celdaHover : "transparent")
        border.width: control.active ? 1.5 : 0
        border.color: Theme.primarioBorde
        Behavior on color { ColorAnimation { duration: 110 } }
    }
}
