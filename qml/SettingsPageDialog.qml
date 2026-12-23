import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

/*
   Ventana reutilizable de una sección de Ajustes. Aporta la cabecera común,
   el cuerpo desplazable y el pie con el botón CERRAR. Cada sección solo
   declara sus propios controles.
*/
Popup {
    id: page

    property string title: ""
    property string subtitle: ""
    property string footerNote: qsTr("Los cambios se guardan automáticamente.")

    default property alias content: pageColumn.data

    width: Math.min(760, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(640, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    background: Rectangle {
        color: Theme.panel
        radius: 24
        border.width: 2
        border.color: Theme.panelBorde
    }

    contentItem: DialogFrame {
        title: page.title
        subtitle: page.subtitle
        onCloseRequested: page.close()

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: pageColumn.implicitHeight + 8
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: pageColumn
                width: parent.width - 6
                spacing: 12
            }
        }

        footer: RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: page.footerNote
                color: Theme.textoTenue
                font.pixelSize: 11
            }

            AppButton {
                text: qsTr("CERRAR")
                primary: true
                implicitWidth: 110
                onClicked: page.close()
            }
        }
    }
}
