import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import Gestor_de_archivos

ApplicationWindow {
    id: window

    width: 1160
    height: 720
    minimumWidth: 980
    minimumHeight: 650
    visible: true
    title: qsTr("Gestor de Archivos · %1").arg(gestor.companyName)
    color: Theme.fondo

    property bool showingOffice: false

    function openOffice() {
        if (office.hasRoot) {
            showingOffice = true
        } else {
            // Sin ruta configurada, se abre el selector en la carpeta de inicio.
            chooseOfficeRoot()
        }
    }

    function chooseOfficeRoot() {
        officeRootDialog.open()
    }

    function performFactoryReset() {
        generalSettings.close()
        settings.close()
        showingOffice = false
        gestor.resetAll()
        agenda.resetAll()
        office.clearRoot()
        appInfo.resetSetup()
    }

    function openAgendaImport() {
        agendaImportConfirm.open()
    }

    function openAgendaExport() {
        if (agenda.count > 0)
            agendaExportDialog.open()
    }

    // ------------------------------------------------------------------
    // Página principal del tablero
    // ------------------------------------------------------------------
    Item {
        id: mainPage
        anchors.fill: parent
        visible: !window.showingOffice

        Rectangle {
            width: mainSheet.width - 36
            height: 74
            anchors.horizontalCenter: mainSheet.horizontalCenter
            anchors.bottom: mainSheet.bottom
            anchors.bottomMargin: -10
            radius: 28
            color: Theme.hojaApilada2
            border.width: 2
            border.color: Theme.hojaBorde
            z: -2
        }

        Rectangle {
            width: mainSheet.width - 72
            height: 74
            anchors.horizontalCenter: mainSheet.horizontalCenter
            anchors.bottom: mainSheet.bottom
            anchors.bottomMargin: -4
            radius: 28
            color: Theme.hojaApilada1
            border.width: 2
            border.color: Theme.hojaBorde
            z: -1
        }

        Rectangle {
            id: mainSheet
            width: Math.min(1220, parent.width - 36)
            height: parent.height - 36
            anchors.centerIn: parent
            radius: 32
            color: Theme.hoja
            border.width: 2
            border.color: Theme.hojaBorde

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 30
                anchors.rightMargin: 30
                anchors.topMargin: 24
                anchors.bottomMargin: 24
                spacing: 12

                // Cabecera
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: titleRow.implicitWidth + 28
                        implicitHeight: 32
                        radius: 16
                        color: Theme.tituloFondo
                        border.width: 1
                        border.color: Theme.tituloBorde

                        RowLayout {
                            id: titleRow
                            anchors.centerIn: parent
                            spacing: 7

                            Text {
                                text: qsTr("GESTOR DE ARCHIVOS")
                                color: Theme.tituloTexto
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                font.letterSpacing: 1
                            }

                            Text {
                                text: qsTr("· marcadores de webs, archivos y carpetas")
                                color: Theme.textoSuave
                                font.pixelSize: 10
                                font.weight: Font.Normal
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: gestor.companyName
                        color: Theme.subtitulo
                        font.pixelSize: 23
                        font.weight: Font.Bold
                        font.letterSpacing: 1.5
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 2
                        color: Theme.linea
                    }
                }

                // Tablero 8 × 3
                Grid {
                    id: board
                    Layout.fillWidth: true
                    columns: 8
                    spacing: 12

                    readonly property real cellSize: (width - spacing * (columns - 1)) / columns

                    Repeater {
                        model: gestor.model

                        delegate: Rectangle {
                            id: square

                            required property int index
                            required property bool configured
                            required property string iconSource
                            required property string iconText
                            required property string label
                            required property int number

                            width: board.cellSize
                            height: board.cellSize
                            radius: Math.max(12, Math.min(18, width * 0.14))
                            color: configured
                                   ? (squareMouse.containsMouse ? Theme.celdaHover : Theme.celdaConfig)
                                   : (squareMouse.containsMouse ? Theme.celdaHover : Theme.celda)
                            border.width: 2
                            border.color: squareMouse.containsMouse ? Theme.celdaHoverBorde : Theme.celdaBorde
                            scale: squareMouse.containsMouse ? 1.025 : 1.0
                            transformOrigin: Item.Center

                            Behavior on color { ColorAnimation { duration: 110 } }
                            Behavior on scale { NumberAnimation { duration: 90 } }

                            Rectangle {
                                x: 6
                                y: 6
                                implicitWidth: numberText.implicitWidth + 10
                                implicitHeight: 19
                                radius: 9
                                color: square.configured ? Theme.numeroConfigFondo : Theme.numeroFondo
                                border.width: 1
                                border.color: square.configured ? Theme.numeroConfigBorde
                                                                : Theme.numeroBorde

                                Text {
                                    id: numberText
                                    anchors.centerIn: parent
                                    text: square.number
                                    color: square.configured ? Theme.numeroConfigTexto
                                                             : Theme.numeroTexto
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                }
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                width: parent.width - 14
                                spacing: 2

                                Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: Math.min(43, square.height * 0.35)

                                    Image {
                                        anchors.centerIn: parent
                                        width: Math.min(40, square.width * 0.34)
                                        height: width
                                        visible: square.iconSource.length > 0
                                        source: square.iconSource
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: square.iconSource.length === 0
                                        text: square.iconText
                                        color: square.configured ? Theme.textoSuave : Theme.textoTenue
                                        font.pixelSize: Math.min(30, square.width * 0.28)
                                        font.weight: Font.Light
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: square.label
                                    color: square.configured ? Theme.texto : Theme.textoSuave
                                    font.pixelSize: Math.max(9, Math.min(12, square.width * 0.095))
                                    font.weight: Font.DemiBold
                                    horizontalAlignment: Text.AlignHCenter
                                    maximumLineCount: 2
                                    wrapMode: Text.Wrap
                                    elide: Text.ElideRight
                                    lineHeight: 1.05
                                }
                            }

                            MouseArea {
                                id: squareMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (square.configured)
                                        gestor.openBookmark(square.index)
                                    else
                                        bookmarkEditor.openFor(square.index)
                                }
                            }

                            ToolTip.visible: squareMouse.containsMouse
                            ToolTip.text: square.configured
                                          ? qsTr("Hoja %1 · Botón %2: %3").arg(gestor.activeSheet + 1)
                                                .arg(square.number).arg(square.label)
                                          : qsTr("Hoja %1 · Botón %2: configurar")
                                                .arg(gestor.activeSheet + 1).arg(square.number)
                            ToolTip.delay: 700
                        }
                    }
                }

                // Espacio flexible: mantiene la barra inferior compacta.
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                // Barra inferior en una sola línea: Oficina, Agenda y hojas.
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 84
                    Layout.maximumHeight: 84
                    spacing: 14

                    AppButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        text: qsTr("OFICINA")
                        subtitle: qsTr("Explorador de archivos y carpetas")
                        iconText: "▤"
                        primary: true
                        onClicked: window.openOffice()
                    }

                    AppButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        text: qsTr("AGENDA")
                        subtitle: agenda.count === 0
                                  ? qsTr("Contactos y teléfonos")
                                  : qsTr("%1 contacto(s)").arg(agenda.count)
                        iconText: "☎"
                        onClicked: agendaDialog.open()
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        Layout.minimumWidth: 0
                        radius: 22
                        color: Theme.celda
                        border.width: 2
                        border.color: Theme.celdaBorde

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 4

                            Repeater {
                                model: gestor.sheetCount

                                delegate: MenuButton {
                                    required property int index
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    text: qsTr("HOJA %1").arg(index + 1)
                                    active: gestor.activeSheet === index
                                    onClicked: gestor.activeSheet = index
                                }
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: qsTr("GESTOR DE ARCHIVOS · %1 · v%2 · HOJA %3 DE %4")
                          .arg(appInfo.developer).arg(appInfo.version)
                          .arg(gestor.activeSheet + 1).arg(gestor.sheetCount)
                    color: Theme.textoTenue
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            MiniButton {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 18
                anchors.rightMargin: 18
                text: qsTr("⚙  AJUSTES")
                onClicked: settings.open()
            }
        }
    }

    // ------------------------------------------------------------------
    // Página de Oficina
    // ------------------------------------------------------------------
    OficinaView {
        id: officeView
        anchors.fill: parent
        visible: window.showingOffice
        onRequestChooseRoot: window.chooseOfficeRoot()
        onBackToGestor: window.showingOffice = false
    }

    // ------------------------------------------------------------------
    // Diálogos
    // ------------------------------------------------------------------
    FolderDialog {
        id: officeRootDialog
        title: qsTr("Seleccionar carpeta raíz de Oficina")
        currentFolder: office.rootFolderUrl()
        onAccepted: office.setRootFolder(selectedFolder)
    }

    FileDialog {
        id: exportDialog
        title: qsTr("Exportar marcadores")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        nameFilters: [qsTr("Archivos JSON (*.json)"), qsTr("Todos los archivos (*)")]
        currentFile: gestor.suggestedExportName()
        onAccepted: gestor.exportTo(selectedFile)
    }

    FileDialog {
        id: importDialog
        title: qsTr("Importar marcadores")
        fileMode: FileDialog.OpenFile
        nameFilters: [qsTr("Archivos JSON (*.json)"), qsTr("Todos los archivos (*)")]
        onAccepted: gestor.importFrom(selectedFile)
    }

    FileDialog {
        id: agendaImportDialog
        title: qsTr("Importar agenda de contactos")
        fileMode: FileDialog.OpenFile
        nameFilters: [qsTr("Archivos JSON (*.json)"), qsTr("Todos los archivos (*)")]
        onAccepted: agenda.importFrom(selectedFile)
    }

    FileDialog {
        id: agendaExportDialog
        title: qsTr("Exportar agenda de contactos")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        nameFilters: [qsTr("Archivos JSON (*.json)"), qsTr("Todos los archivos (*)")]
        currentFile: agenda.suggestedExportName()
        onAccepted: agenda.exportTo(selectedFile)
    }

    Dialog {
        id: agendaImportConfirm
        title: qsTr("Importar agenda")
        modal: true
        anchors.centerIn: Overlay.overlay
        width: 440
        standardButtons: Dialog.Yes | Dialog.No
        closePolicy: Popup.CloseOnEscape

        contentItem: Text {
            width: agendaImportConfirm.availableWidth
            text: qsTr("Se reemplazarán los contactos actuales de la agenda por los del archivo que elijas. Los marcadores no se modifican.\n\n¿Quieres continuar?")
            color: Theme.texto
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        onAccepted: agendaImportDialog.open()
    }

    EditBoardDialog {
        id: editPanel
        onEditRequested: function(index) {
            bookmarkEditor.openFor(index)
        }
    }

    BookmarkEditor {
        id: bookmarkEditor
    }

    InstructionsDialog {
        id: instructions
    }

    AgendaDialog {
        id: agendaDialog
    }

    SettingsDialog {
        id: settings

        onGeneralRequested: generalSettings.open()
        onBookmarksRequested: bookmarksSettings.open()
        onAgendaRequested: agendaSettings.open()
        onOfficeRequested: officeSettings.open()
        onInstructionsRequested: instructions.open()
        onAboutRequested: aboutDialog.open()
    }

    GeneralSettingsDialog {
        id: generalSettings

        onResetRequested: window.performFactoryReset()
    }

    BookmarksSettingsDialog {
        id: bookmarksSettings

        onEditRequested: {
            bookmarksSettings.close()
            settings.close()
            editPanel.open()
        }
        onExportRequested: {
            bookmarksSettings.close()
            settings.close()
            exportDialog.open()
        }
        onImportRequested: {
            bookmarksSettings.close()
            settings.close()
            importDialog.open()
        }
    }

    AgendaSettingsDialog {
        id: agendaSettings

        onOpenAgendaRequested: {
            agendaSettings.close()
            settings.close()
            agendaDialog.open()
        }
        onImportRequested: {
            agendaSettings.close()
            settings.close()
            window.openAgendaImport()
        }
        onExportRequested: {
            agendaSettings.close()
            settings.close()
            window.openAgendaExport()
        }
    }

    OfficeSettingsDialog {
        id: officeSettings

        onChooseRootRequested: {
            officeSettings.close()
            settings.close()
            window.chooseOfficeRoot()
        }
        onOpenOfficeRequested: {
            officeSettings.close()
            settings.close()
            window.openOffice()
        }
    }

    AboutDialog {
        id: aboutDialog
    }

    WelcomeDialog {
        id: welcome

        onImportBookmarksRequested: importDialog.open()
        onImportAgendaRequested: window.openAgendaImport()
        onConfigureOfficeRequested: window.chooseOfficeRoot()
        onOpenSettingsRequested: settings.open()
    }

    Timer {
        interval: 400
        running: !appInfo.setupCompleted
        repeat: false
        onTriggered: welcome.open()
    }

    Shortcut {
        sequence: "F1"
        onActivated: instructions.open()
    }

    // ------------------------------------------------------------------
    // Avisos
    // ------------------------------------------------------------------
    Rectangle {
        id: toast

        width: Math.min(560, window.width - 80)
        height: toastText.implicitHeight + 28
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        radius: 13
        color: toast.isError ? Theme.peligro : Theme.exito
        opacity: 0
        visible: opacity > 0
        z: 2000

        property bool isError: false

        Behavior on opacity { NumberAnimation { duration: 160 } }

        function show(text, error) {
            toastText.text = text
            toast.isError = !!error
            toast.opacity = 1
            toastTimer.restart()
        }

        Text {
            id: toastText
            anchors.fill: parent
            anchors.margins: 14
            color: "white"
            font.pixelSize: 13
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignVCenter
        }

        Timer {
            id: toastTimer
            interval: 4200
            onTriggered: toast.opacity = 0
        }
    }

    Connections {
        target: gestor
        function onInfo(message) { toast.show(message, false) }
        function onError(message) { toast.show(message, true) }
    }

    Connections {
        target: office
        function onInfo(message) { toast.show(message, false) }
        function onError(message) { toast.show(message, true) }
    }

    Connections {
        target: agenda
        function onInfo(message) { toast.show(message, false) }
        function onError(message) { toast.show(message, true) }
    }
}
