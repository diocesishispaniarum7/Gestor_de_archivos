import QtQuick
import QtQuick.Layouts
import Gestor_de_archivos

/* Ajustes de la agenda: abrir, importar y exportar contactos. */
SettingsPageDialog {
    id: agendaDialog

    signal openAgendaRequested()
    signal importRequested()
    signal exportRequested()

    title: qsTr("AGENDA")
    subtitle: qsTr("Contactos y teléfonos de la empresa, con búsqueda e importación.")

    AppButton {
        Layout.fillWidth: true
        text: qsTr("ABRIR AGENDA")
        subtitle: agenda.count === 0
                  ? qsTr("La agenda está vacía")
                  : qsTr("%1 contacto(s) guardados").arg(agenda.count)
        iconText: "☎"
        primary: true
        onClicked: agendaDialog.openAgendaRequested()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        AppButton {
            Layout.fillWidth: true
            text: qsTr("IMPORTAR AGENDA")
            subtitle: qsTr("Reemplazar la agenda con un archivo .json")
            iconText: "↑"
            onClicked: agendaDialog.importRequested()
        }

        AppButton {
            Layout.fillWidth: true
            enabled: agenda.count > 0
            opacity: enabled ? 1 : 0.45
            text: qsTr("EXPORTAR AGENDA")
            subtitle: qsTr("Guardar una copia de los contactos")
            iconText: "↓"
            onClicked: agendaDialog.exportRequested()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    InstructionBlock {
        title: qsTr("Cómo funciona la agenda")
        items: [
            qsTr("Cada contacto puede tener empresa, persona, dos teléfonos y correo electrónico."),
            qsTr("La búsqueda filtra por empresa, persona, teléfono o correo, sin distinguir mayúsculas ni tildes."),
            qsTr("Desde la agenda puedes llamar, enviar un correo, editar o eliminar cada contacto."),
            qsTr("Importar reemplaza la agenda actual. Puedes exportar antes una copia de seguridad."),
            qsTr("También se puede importar el archivo de contactos del gestor antiguo.")
        ]
    }

    Text {
        Layout.fillWidth: true
        text: qsTr("Archivo de datos: %1").arg(agenda.dataFilePath)
        color: Theme.textoTenue
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }
}
