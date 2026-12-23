import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

/*
   Menú central de Ajustes. Cada sección abre su propia ventana para que la
   configuración no se amontone en un único panel.
*/
Popup {
    id: settings

    signal generalRequested()
    signal bookmarksRequested()
    signal agendaRequested()
    signal officeRequested()
    signal instructionsRequested()
    signal aboutRequested()

    width: Math.min(720, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(520, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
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
        title: qsTr("AJUSTES")
        subtitle: qsTr("Elige una sección para abrirla en su propia ventana.")
        onCloseRequested: settings.close()

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 12
            rowSpacing: 12

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("GENERAL")
                subtitle: qsTr("Nombre de la empresa y primera puesta en marcha")
                iconText: "⚙"
                onClicked: settings.generalRequested()
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("MARCADORES")
                subtitle: qsTr("Editar la hoja, ordenar y copias de seguridad")
                iconText: "✎"
                onClicked: settings.bookmarksRequested()
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("AGENDA")
                subtitle: qsTr("Contactos, importación y exportación")
                iconText: "☎"
                onClicked: settings.agendaRequested()
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("OFICINA")
                subtitle: qsTr("Carpeta raíz del explorador de archivos")
                iconText: "📁"
                onClicked: settings.officeRequested()
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("INSTRUCCIONES")
                subtitle: qsTr("Guía de uso y dónde se guardan los datos")
                iconText: "?"
                onClicked: settings.instructionsRequested()
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 78
                text: qsTr("ACERCA DE")
                subtitle: qsTr("Versión, tecnologías Qt/QML y aviso de uso")
                iconText: "ℹ"
                onClicked: settings.aboutRequested()
            }
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("Los cambios se guardan automáticamente en este equipo.")
            color: Theme.textoTenue
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        footer: RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: qsTr("Gestor de Archivos · v%1").arg(appInfo.version)
                color: Theme.textoTenue
                font.pixelSize: 11
            }

            AppButton {
                text: qsTr("CERRAR")
                implicitWidth: 110
                onClicked: settings.close()
            }
        }
    }
}
