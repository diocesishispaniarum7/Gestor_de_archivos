import QtQuick
import QtQuick.Controls.Basic
import Gestor_de_archivos

/* Botón de cierre reutilizable para todas las ventanas emergentes. */
Button {
    id: control

    implicitWidth: 38
    implicitHeight: 38
    flat: true
    hoverEnabled: true
    font.pixelSize: 24

    contentItem: Text {
        text: "×"
        color: control.hovered ? Theme.texto : Theme.textoTenue
        font: control.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: 10
        color: control.hovered ? Theme.celdaHover : "transparent"
    }
}
