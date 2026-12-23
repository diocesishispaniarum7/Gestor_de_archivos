import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Popup {
    id: instructions

    width: Math.min(780, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(740, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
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

    contentItem: ColumnLayout {
        width: instructions.availableWidth
        height: instructions.availableHeight
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 16
            Layout.topMargin: 18
            Layout.bottomMargin: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: qsTr("INSTRUCCIONES")
                    color: Theme.tituloTexto
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }

                Text {
                    text: qsTr("Gestor de Archivos · versión C++ / QML")
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }
            }

            CloseButton {
                onClicked: instructions.close()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            implicitHeight: 2
            color: Theme.linea
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 24
            Layout.rightMargin: 16
            Layout.topMargin: 16
            Layout.bottomMargin: 20
            clip: true
            contentWidth: width
            contentHeight: body.implicitHeight + 8
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: body
                width: parent.width - 4
                spacing: 20

                InstructionBlock {
                    title: qsTr("El tablero de marcadores")
                    items: [
                        qsTr("Puedes volver a abrir esta guía desde Ajustes (⚙) → Instrucciones o pulsando F1."),
                        qsTr("Los botones HOJA 1, HOJA 2 y HOJA 3 cambian de hoja; cada hoja tiene 24 botones."),
                        qsTr("La numeración es continua: Hoja 1 (1–24), Hoja 2 (25–48) y Hoja 3 (49–72)."),
                        qsTr("Un clic en un botón configurado abre su enlace o su archivo."),
                        qsTr("Un clic en un botón vacío abre la ventana para configurarlo."),
                        qsTr("En Enlace URL se admiten direcciones http:// y https://. En Ruta de archivo se puede pegar una ruta local o usar el botón Elegir...")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Editar y ordenar")
                    items: [
                        qsTr("Abre Ajustes (⚙) → Marcadores → Editar para ver los 24 botones de la hoja activa y elegir cuál quieres cambiar."),
                        qsTr("Cada marcador puede tener un icono predefinido, un emoji o la URL de una imagen."),
                        qsTr("El botón REORDENAR A-Z coloca los marcadores de la hoja ordenados alfabéticamente por su etiqueta."),
                        qsTr("Los cambios se guardan automáticamente en el equipo.")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Agenda de contactos")
                    items: [
                        qsTr("El botón AGENDA abre la agenda telefónica de la empresa, que empieza vacía en una instalación nueva."),
                        qsTr("Puedes añadir contactos con empresa, persona, dos teléfonos y correo, o importar una agenda guardada en .json."),
                        qsTr("Los contactos se agrupan por empresa, como en el gestor antiguo. Pulsa una empresa para plegar o desplegar sus contactos, o usa PLEGAR TODO / DESPLEGAR TODO."),
                        qsTr("La búsqueda filtra por empresa, persona, teléfono o correo, sin distinguir mayúsculas ni tildes."),
                        qsTr("Cada contacto permite llamar, enviar un correo, editarlo o eliminarlo, y cada empresa tiene su propio botón + CONTACTO."),
                        qsTr("El botón Volver al gestor cierra la agenda y regresa al tablero principal.")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Gestor documentos Oficina")
                    items: [
                        qsTr("La carpeta raíz de Oficina se elige en Ajustes → Oficina. Si todavía no está configurada, el botón OFICINA abre el selector en tu carpeta de inicio."),
                        qsTr("La carpeta elegida se recuerda como carpeta raíz por defecto y se puede cambiar cuando quieras."),
                        qsTr("Así puedes tener los archivos en cualquier lugar del ordenador; el gestor no copia ni importa los archivos antiguos."),
                        qsTr("Desde Oficina se navega por carpetas, se busca por nombre y se abren los archivos con la aplicación del sistema."),
                        qsTr("Los botones Ubicación y Guardar copia... permiten mostrar el archivo en el explorador o guardar una copia en otra carpeta.")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Ajustes generales")
                    items: [
                        qsTr("En Ajustes → General puedes cambiar el nombre de la empresa. Por defecto aparece «Empresa ejemplo»."),
                        qsTr("El botón RESTABLECER APLICACIÓN borra los marcadores, la agenda, la empresa y la carpeta raíz de Oficina, y vuelve a mostrar la bienvenida de primera puesta en marcha."),
                        qsTr("El reinicio no se puede deshacer: exporta antes una copia si quieres conservar los datos.")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Copias de seguridad y migración")
                    items: [
                        qsTr("Ajustes (⚙) → Marcadores → Exportar guarda las tres hojas de marcadores en un único archivo .json."),
                        qsTr("Ajustes (⚙) → Marcadores → Importar carga un archivo .json. También se puede importar el archivo marcadores.json del gestor antiguo."),
                        qsTr("La agenda se guarda por separado y se puede importar o exportar desde Ajustes → Agenda."),
                        qsTr("Si el archivo importado contiene rutas de otro equipo, los marcadores se conservan, pero habrá que actualizar esas rutas.")
                    ]
                }

                InstructionBlock {
                    title: qsTr("Dónde se guardan los datos")
                    items: [
                        qsTr("Los marcadores se guardan en un archivo JSON dentro de la carpeta de datos de la aplicación."),
                        qsTr("Ruta de marcadores: %1").arg(gestor.dataFilePath),
                        qsTr("Ruta de la agenda: %1").arg(agenda.dataFilePath),
                        qsTr("La configuración (empresa, carpeta raíz de Oficina, etc.) se guarda en config.ini. No se usa el registro de Windows."),
                        appInfo.portableActive
                            ? qsTr("Modo portable activo: todo se guarda en la carpeta datos junto al programa, para poder llevarlo en un USB.")
                            : qsTr("Modo usuario: para activar el modo portable, crea un archivo portable.txt junto al ejecutable o inicia la aplicación con --portable."),
                        qsTr("Carpeta de datos actual: %1").arg(appInfo.dataLocation)
                    ]
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            implicitHeight: 1
            color: Theme.celdaBorde
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 12
            Layout.bottomMargin: 18
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: qsTr("Gestor de Archivos · v%1").arg(appInfo.version)
                color: Theme.textoTenue
                font.pixelSize: 11
            }

            AppButton {
                text: qsTr("CERRAR")
                primary: true
                implicitWidth: 110
                onClicked: instructions.close()
            }
        }
    }
}
