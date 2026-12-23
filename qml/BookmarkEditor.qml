import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import Gestor_de_archivos

Popup {
    id: editor

    property int squareIndex: -1
    property int sheetNumber: 1
    property bool editing: false
    property string selectedIcon: "internet"
    readonly property int displayNumber: sheetNumber * gestor.squaresPerSheet + squareIndex + 1
    readonly property string customIcon: customField.text.trim()

    width: Math.min(640, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(730, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    function openFor(index) {
        squareIndex = index
        sheetNumber = gestor.activeSheet + 1
        const bookmark = gestor.bookmark(index)
        editing = !!bookmark.configured

        if (editing) {
            selectedIcon = bookmark.icon
            customField.text = gestor.iconKeys.indexOf(bookmark.icon) === -1 ? bookmark.icon : ""
            labelField.text = bookmark.label
            if (bookmark.isFile) {
                pathField.text = bookmark.path
                urlField.text = ""
            } else {
                urlField.text = bookmark.url
                pathField.text = ""
            }
        } else {
            selectedIcon = "internet"
            customField.text = ""
            labelField.text = ""
            urlField.text = ""
            pathField.text = ""
        }

        errorLabel.text = ""
        open()
        urlField.forceActiveFocus()
    }

    function save() {
        const icon = customIcon.length > 0 ? customIcon : selectedIcon
        const result = gestor.saveBookmark(squareIndex, icon,
                                           urlField.text, pathField.text,
                                           labelField.text)
        if (result && result.length > 0) {
            errorLabel.text = result
            return
        }
        close()
    }

    background: Rectangle {
        color: Theme.panel
        radius: 24
        border.width: 2
        border.color: Theme.panelBorde
    }

    contentItem: ColumnLayout {
        width: editor.availableWidth
        height: editor.availableHeight
        spacing: 0

        // Cabecera
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 16
            Layout.topMargin: 18
            Layout.bottomMargin: 12
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: (editor.editing ? qsTr("EDITAR BOTÓN %1") : qsTr("CONFIGURAR BOTÓN %1"))
                          .arg(editor.displayNumber)
                    color: Theme.tituloTexto
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    font.letterSpacing: 0.6
                }

                Text {
                    text: qsTr("Hoja %1 de %2").arg(editor.sheetNumber).arg(gestor.sheetCount)
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }
            }

            CloseButton {
                onClicked: editor.close()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 22
            implicitHeight: 2
            color: Theme.linea
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 22
            Layout.rightMargin: 16
            Layout.topMargin: 14
            clip: true
            contentWidth: width
            contentHeight: form.implicitHeight + 8
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: form
                width: parent.width - 4
                spacing: 14

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    Text {
                        text: qsTr("Icono")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 6
                        columnSpacing: 8
                        rowSpacing: 8

                        Repeater {
                            model: gestor.iconKeys

                            delegate: Rectangle {
                                id: iconOption
                                required property string modelData
                                readonly property bool selected: editor.selectedIcon === modelData
                                                                 && editor.customIcon.length === 0

                                Layout.fillWidth: true
                                Layout.preferredHeight: 54
                                radius: 12
                                color: selected ? Theme.chipConfigFondo
                                                : (iconMouse.containsMouse ? Theme.celdaHover : Theme.celda)
                                border.width: selected ? 2.5 : 1.5
                                border.color: selected ? Theme.tituloTexto : Theme.celdaBorde

                                Image {
                                    anchors.centerIn: parent
                                    width: 32
                                    height: 32
                                    source: gestor.iconSource(modelData)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }

                                MouseArea {
                                    id: iconMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        editor.selectedIcon = modelData
                                        customField.text = ""
                                    }
                                }

                                ToolTip.visible: iconMouse.containsMouse
                                ToolTip.text: gestor.iconLabel(modelData)
                                ToolTip.delay: 500
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            visible: editor.customIcon.length > 0
                            implicitWidth: 42
                            implicitHeight: 42
                            radius: 10
                            color: Theme.celda
                            border.width: 1.5
                            border.color: Theme.celdaBorde

                            Image {
                                anchors.fill: parent
                                anchors.margins: 5
                                visible: editor.customIcon.startsWith("http")
                                         || editor.customIcon.startsWith("file:")
                                         || editor.customIcon.startsWith("data:image/")
                                source: visible ? editor.customIcon : ""
                                fillMode: Image.PreserveAspectFit
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !editor.customIcon.startsWith("http")
                                         && !editor.customIcon.startsWith("file:")
                                         && !editor.customIcon.startsWith("data:image/")
                                text: editor.customIcon
                                font.pixelSize: 22
                            }
                        }

                        AppTextField {
                            id: customField
                            Layout.fillWidth: true
                            placeholderText: qsTr("O escribe un emoji o pega una URL de imagen...")
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("Etiqueta (opcional)")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    AppTextField {
                        id: labelField
                        Layout.fillWidth: true
                        placeholderText: qsTr("Ej.: Google, Mi documentación...")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("Enlace URL")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    AppTextField {
                        id: urlField
                        Layout.fillWidth: true
                        placeholderText: "https://ejemplo.com"
                        inputMethodHints: Qt.ImhUrlCharactersOnly
                        onTextEdited: {
                            if (text.trim().length > 0)
                                pathField.text = ""
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("Ruta de archivo o carpeta")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        AppTextField {
                            id: pathField
                            Layout.fillWidth: true
                            placeholderText: "/home/usuario/archivo.ext"
                            font.family: "monospace"
                            onTextEdited: {
                                if (text.trim().length > 0)
                                    urlField.text = ""
                            }
                        }

                        Button {
                            id: chooseFileButton
                            text: qsTr("Archivo...")
                            implicitHeight: 40
                            implicitWidth: 84
                            contentItem: Text {
                                text: chooseFileButton.text
                                color: Theme.chipTexto
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 10
                                color: chooseFileButton.hovered ? Theme.celdaHover : Theme.celda
                                border.width: 1.5
                                border.color: Theme.celdaBorde
                            }
                            onClicked: pickFile.open()
                        }

                        Button {
                            id: chooseFolderButton
                            text: qsTr("Carpeta...")
                            implicitHeight: 40
                            implicitWidth: 88
                            contentItem: Text {
                                text: chooseFolderButton.text
                                color: Theme.chipTexto
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 10
                                color: chooseFolderButton.hovered ? Theme.celdaHover : Theme.celda
                                border.width: 1.5
                                border.color: Theme.celdaBorde
                            }
                            onClicked: pickFolder.open()
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Si escribes una ruta y un enlace a la vez, se pedirá que dejes solo uno.")
                        color: Theme.textoTenue
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }
                }

                Text {
                    id: errorLabel
                    Layout.fillWidth: true
                    visible: text.length > 0
                    color: Theme.peligro
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.preferredHeight: 4 }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 22
            implicitHeight: 1
            color: Theme.celdaBorde
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 22
            Layout.topMargin: 12
            Layout.bottomMargin: 18
            spacing: 10

            AppButton {
                visible: editor.editing
                text: qsTr("ELIMINAR")
                danger: true
                implicitWidth: 120
                onClicked: confirmDelete.open()
            }

            Item { Layout.fillWidth: true }

            AppButton {
                text: qsTr("CANCELAR")
                implicitWidth: 120
                onClicked: editor.close()
            }

            AppButton {
                text: qsTr("GUARDAR")
                primary: true
                implicitWidth: 130
                onClicked: editor.save()
            }
        }
    }

    FileDialog {
        id: pickFile
        title: qsTr("Elegir archivo")
        fileMode: FileDialog.OpenFile
        onAccepted: {
            pathField.text = gestor.fileUrlToPath(selectedFile.toString())
            urlField.text = ""
        }
    }

    FolderDialog {
        id: pickFolder
        title: qsTr("Elegir carpeta")
        onAccepted: {
            pathField.text = gestor.fileUrlToPath(selectedFolder.toString())
            urlField.text = ""
        }
    }

    Dialog {
        id: confirmDelete
        title: qsTr("Eliminar marcador")
        modal: true
        anchors.centerIn: Overlay.overlay
        width: Math.min(400, (Overlay.overlay ? Overlay.overlay.width : 800) - 40)
        standardButtons: Dialog.Yes | Dialog.No
        closePolicy: Popup.CloseOnEscape

        contentItem: Text {
            text: qsTr("¿Seguro que quieres eliminar el marcador del botón %1?").arg(editor.displayNumber)
            color: Theme.texto
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        onAccepted: {
            gestor.deleteBookmark(editor.squareIndex)
            editor.close()
        }
    }
}
