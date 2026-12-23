import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

/* Ajustes generales: nombre de la empresa, puesta en marcha y reinicio. */
SettingsPageDialog {
    id: generalDialog

    signal resetRequested()

    title: qsTr("GENERAL")
    subtitle: qsTr("Nombre de la empresa y datos básicos de la aplicación.")

    function saveCompany() {
        gestor.companyName = companyField.text
        companyStatus.text = qsTr("Nombre de la empresa actualizado.")
    }

    onOpened: {
        companyField.text = gestor.companyName
        companyStatus.text = ""
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: qsTr("Nombre de la empresa")
            color: Theme.texto
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            AppTextField {
                id: companyField
                Layout.fillWidth: true
                placeholderText: qsTr("Ej.: Hotel Calypso****")
                onAccepted: generalDialog.saveCompany()
            }

            AppButton {
                text: qsTr("GUARDAR")
                primary: true
                implicitWidth: 116
                onClicked: generalDialog.saveCompany()
            }
        }

        Text {
            id: companyStatus
            Layout.fillWidth: true
            text: ""
            color: Theme.exito
            font.pixelSize: 11
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("El nombre aparece en la cabecera del tablero y en Oficina.")
            color: Theme.textoTenue
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    InstructionBlock {
        title: qsTr("Primera puesta en marcha")
        items: [
            qsTr("El tablero empieza vacío: puedes importar tus marcadores o crear los botones uno a uno."),
            qsTr("La agenda también empieza vacía: añade contactos o importa una agenda guardada."),
            qsTr("En la sección Oficina puedes elegir la carpeta raíz que quieres explorar."),
            qsTr("Todos los cambios se guardan automáticamente en este equipo.")
        ]
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: dataLayout.implicitHeight + 28
        radius: 14
        color: Theme.celda
        border.width: 1
        border.color: Theme.celdaBorde

        ColumnLayout {
            id: dataLayout
            anchors.fill: parent
            anchors.margins: 14
            spacing: 6

            Text {
                Layout.fillWidth: true
                text: qsTr("DATOS Y CONFIGURACIÓN")
                color: Theme.textoTenue
                font.pixelSize: 11
                font.weight: Font.DemiBold
                font.letterSpacing: 0.8
            }

            Text {
                Layout.fillWidth: true
                text: appInfo.portableActive
                      ? qsTr("Modo portable: los datos se guardan en la carpeta datos junto al programa.")
                      : qsTr("Modo usuario: los datos se guardan en tu carpeta de usuario. Para activar el modo portable, crea un archivo portable.txt junto al ejecutable.")
                color: Theme.texto
                font.pixelSize: 12
                lineHeight: 1.2
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Carpeta de datos: %1").arg(appInfo.dataLocation)
                color: Theme.textoTenue
                font.pixelSize: 11
                wrapMode: Text.WrapAnywhere
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Configuración: %1").arg(appInfo.settingsLocation)
                color: Theme.textoTenue
                font.pixelSize: 11
                wrapMode: Text.WrapAnywhere
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("No se usa el registro de Windows: toda la configuración se guarda en config.ini.")
                color: Theme.textoTenue
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: resetLayout.implicitHeight + 28
        radius: 14
        color: Qt.rgba(Theme.peligro.r, Theme.peligro.g, Theme.peligro.b,
                       Theme.dark ? 0.12 : 0.07)
        border.width: 1
        border.color: Qt.rgba(Theme.peligro.r, Theme.peligro.g, Theme.peligro.b, 0.45)

        ColumnLayout {
            id: resetLayout
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: qsTr("REINICIO COMPLETO")
                color: Theme.peligro
                font.pixelSize: 12
                font.weight: Font.Bold
                font.letterSpacing: 0.6
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Borra los marcadores, la agenda, el nombre de la empresa y la carpeta raíz de Oficina. Después se mostrará de nuevo la bienvenida de primera puesta en marcha.")
                color: Theme.textoSuave
                font.pixelSize: 12
                lineHeight: 1.25
                wrapMode: Text.WordWrap
            }

            AppButton {
                Layout.fillWidth: true
                text: qsTr("RESTABLECER APLICACIÓN")
                subtitle: qsTr("Dejar el programa como recién instalado")
                iconText: "↺"
                danger: true
                onClicked: resetConfirm.open()
            }
        }
    }

    Dialog {
        id: resetConfirm
        title: qsTr("Restablecer la aplicación")
        modal: true
        anchors.centerIn: Overlay.overlay
        width: Math.min(480, (Overlay.overlay ? Overlay.overlay.width : 800) - 40)
        standardButtons: Dialog.Yes | Dialog.No
        closePolicy: Popup.CloseOnEscape

        contentItem: ColumnLayout {
            Text {
                Layout.fillWidth: true
                text: qsTr("Se borrarán los marcadores, la agenda, el nombre de la empresa y la carpeta raíz de Oficina. Esta acción no se puede deshacer.\n\n¿Quieres restablecer la aplicación?")
                color: Theme.texto
                font.pixelSize: 13
                lineHeight: 1.25
                wrapMode: Text.WordWrap
            }
        }

        onAccepted: generalDialog.resetRequested()
    }
}
