import QtQuick
import Gestor_de_archivos

/* Texto que abre un enlace externo al pulsarlo. Se reutiliza en el About. */
Text {
    id: root

    property string url: ""

    color: Theme.primario
    font.pixelSize: 12
    font.underline: hoverArea.containsMouse

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.url.length > 0)
                Qt.openUrlExternally(root.url)
        }
    }
}
