import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Popup {
    id: welcome

    signal importBookmarksRequested()
    signal importAgendaRequested()
    signal configureOfficeRequested()
    signal openSettingsRequested()

    width: Math.min(700, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(560, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    function startFromScratch() {
        appInfo.completeSetup()
        close()
    }

    onClosed: appInfo.completeSetup()

    background: Rectangle {
        color: Theme.panel
        radius: 24
        border.width: 2
        border.color: Theme.panelBorde
    }

    contentItem: DialogFrame {
        title: qsTr("BIENVENIDO AL GESTOR DE ARCHIVOS")
        subtitle: qsTr("Primera puesta en marcha · todo empieza en blanco y lo configuras a tu gusto")
        onCloseRequested: welcome.startFromScratch()

        Text {
            Layout.fillWidth: true
            text: qsTr("El tablero de marcadores y la agenda están vacíos. Puedes importar una copia guardada, configurar la carpeta de Oficina o empezar creando tus propios botones.")
            color: Theme.textoSuave
            font.pixelSize: 13
            lineHeight: 1.3
            wrapMode: Text.WordWrap
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 10

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                text: qsTr("IMPORTAR MARCADORES")
                subtitle: qsTr("Cargar una copia .json de las tres hojas")
                iconText: "↑"
                onClicked: {
                    appInfo.completeSetup()
                    welcome.close()
                    welcome.importBookmarksRequested()
                }
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                text: qsTr("IMPORTAR AGENDA")
                subtitle: qsTr("Cargar contactos desde un archivo .json")
                iconText: "☎"
                onClicked: {
                    appInfo.completeSetup()
                    welcome.close()
                    welcome.importAgendaRequested()
                }
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                text: qsTr("CONFIGURAR OFICINA")
                subtitle: qsTr("Elegir la carpeta raíz del explorador")
                iconText: "📁"
                onClicked: {
                    appInfo.completeSetup()
                    welcome.close()
                    welcome.configureOfficeRequested()
                }
            }

            AppButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                text: qsTr("ABRIR AJUSTES")
                subtitle: qsTr("Ver todas las opciones del gestor")
                iconText: "⚙"
                onClicked: {
                    appInfo.completeSetup()
                    welcome.close()
                    welcome.openSettingsRequested()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("Puedes volver a Ajustes en cualquier momento con el botón ⚙ de la cabecera.")
            color: Theme.textoTenue
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        footer: RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            Layout.fillWidth: true
            text: qsTr("No se importan datos antiguos automáticamente.")
            color: Theme.textoTenue
            font.pixelSize: 11
        }

        AppButton {
            text: qsTr("EMPEZAR EN BLANCO")
            primary: true
            implicitWidth: 184
            onClicked: welcome.startFromScratch()
        }
        }
    }
}
