import QtQuick
import QtQuick.Controls.Basic
import Gestor_de_archivos

TextField {
    id: control

    color: Theme.entradaTexto
    placeholderTextColor: Theme.textoTenue
    selectionColor: Theme.primario
    selectedTextColor: Theme.primarioTexto
    selectByMouse: true
    leftPadding: 12
    rightPadding: 12
    topPadding: 9
    bottomPadding: 9
    implicitHeight: 40

    background: Rectangle {
        radius: 10
        color: control.activeFocus ? Theme.entradaFocoFondo : Theme.entradaFondo
        border.width: control.activeFocus ? 2 : 1.5
        border.color: control.activeFocus ? Theme.entradaFocoBorde : Theme.entradaBorde
        Behavior on color { ColorAnimation { duration: 120 } }
    }
}
