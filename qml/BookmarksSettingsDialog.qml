import QtQuick
import QtQuick.Layouts
import Gestor_de_archivos

/* Ajustes de marcadores: edición, orden y copias de seguridad. */
SettingsPageDialog {
    id: bookmarksDialog

    signal editRequested()
    signal exportRequested()
    signal importRequested()

    title: qsTr("MARCADORES")
    subtitle: qsTr("Edita la hoja activa, ordena sus botones o guarda una copia de seguridad.")

    AppButton {
        Layout.fillWidth: true
        text: qsTr("EDITAR HOJA ACTUAL")
        subtitle: qsTr("Elegir un botón de la hoja %1 para cambiar su marcador")
                  .arg(gestor.activeSheet + 1)
        iconText: "✎"
        onClicked: bookmarksDialog.editRequested()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        AppButton {
            Layout.fillWidth: true
            text: qsTr("EXPORTAR")
            subtitle: qsTr("Guardar las tres hojas en un archivo .json")
            iconText: "↓"
            onClicked: bookmarksDialog.exportRequested()
        }

        AppButton {
            Layout.fillWidth: true
            text: qsTr("IMPORTAR")
            subtitle: qsTr("Cargar marcadores desde un archivo .json")
            iconText: "↑"
            onClicked: bookmarksDialog.importRequested()
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        MiniButton {
            text: qsTr("REORDENAR HOJA A-Z")
            onClicked: gestor.reorderActiveSheet()
        }

        Item { Layout.fillWidth: true }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    InstructionBlock {
        title: qsTr("Cómo se guardan los marcadores")
        items: [
            qsTr("Cada hoja tiene 24 botones y el tablero completo son 3 hojas."),
            qsTr("EXPORTAR guarda las tres hojas en un único archivo .json que puedes volver a importar."),
            qsTr("También se puede importar el archivo marcadores.json del gestor antiguo."),
            qsTr("Si el archivo contiene rutas de otro equipo, los marcadores se conservan, pero habrá que actualizar esas rutas.")
        ]
    }

    Text {
        Layout.fillWidth: true
        text: qsTr("Archivo de datos: %1").arg(gestor.dataFilePath)
        color: Theme.textoTenue
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }
}
