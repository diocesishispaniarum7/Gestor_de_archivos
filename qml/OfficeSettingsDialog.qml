import QtQuick
import QtQuick.Layouts
import Gestor_de_archivos

/* Ajustes de Oficina: carpeta raíz del explorador y ayuda de uso. */
SettingsPageDialog {
    id: officeDialog

    signal chooseRootRequested()
    signal openOfficeRequested()

    title: qsTr("OFICINA")
    subtitle: qsTr("Carpeta raíz del explorador de archivos y carpetas.")

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 44
        radius: 11
        color: Theme.celda
        border.width: 1.5
        border.color: Theme.celdaBorde

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8

            Text {
                text: qsTr("Carpeta raíz:")
                color: Theme.tituloTexto
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                Layout.fillWidth: true
                text: office.hasRoot ? office.rootPath : qsTr("Sin configurar")
                color: office.hasRoot ? Theme.texto : Theme.textoTenue
                font.pixelSize: 12
                elide: Text.ElideMiddle
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        AppButton {
            Layout.fillWidth: true
            text: qsTr("ELEGIR CARPETA RAÍZ")
            subtitle: qsTr("Seleccionar cualquier carpeta del equipo")
            iconText: "📁"
            onClicked: officeDialog.chooseRootRequested()
        }

        AppButton {
            Layout.fillWidth: true
            enabled: office.hasRoot
            opacity: enabled ? 1 : 0.45
            text: qsTr("ABRIR OFICINA")
            subtitle: qsTr("Explorar la carpeta configurada")
            iconText: "▤"
            primary: true
            onClicked: officeDialog.openOfficeRequested()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    InstructionBlock {
        title: qsTr("Cómo funciona Oficina")
        items: [
            qsTr("La carpeta elegida se recuerda como carpeta raíz por defecto."),
            qsTr("Desde Oficina puedes navegar por carpetas, buscar por nombre y abrir archivos con la aplicación del sistema."),
            qsTr("Si todavía no has elegido una carpeta, el botón OFICINA abre el selector en tu carpeta de inicio."),
            qsTr("Los botones Ubicación y Guardar copia... permiten mostrar el archivo en el explorador o guardar una copia en otra carpeta."),
            qsTr("El gestor no copia ni importa automáticamente archivos de otras ubicaciones.")
        ]
    }
}
