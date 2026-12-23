import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import Gestor_de_archivos

Item {
    id: root

    signal requestChooseRoot()
    signal backToGestor()

    focus: visible
    Keys.onEscapePressed: root.backToGestor()

    property int pendingCopyRow: -1
    property string pendingCopyName: ""

    Rectangle {
        id: sheet
        width: Math.min(1180, parent.width - 32)
        height: parent.height - 32
        anchors.centerIn: parent
        radius: 30
        color: Theme.hoja
        border.width: 2
        border.color: Theme.hojaBorde

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 30
            anchors.rightMargin: 30
            anchors.topMargin: 24
            anchors.bottomMargin: 24
            spacing: 14

            // Cabecera
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: titleText.implicitWidth + 28
                    implicitHeight: 32
                    radius: 16
                    color: Theme.tituloFondo
                    border.width: 1
                    border.color: Theme.tituloBorde

                    Text {
                        id: titleText
                        anchors.centerIn: parent
                        text: qsTr("GESTOR DOCUMENTOS OFICINA")
                        color: Theme.tituloTexto
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: gestor.companyName
                    color: Theme.subtitulo
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 2
                    color: Theme.linea
                }
            }

            // Buscador: atrás a la izquierda, búsqueda centrada y cambio de
            // carpeta raíz a la derecha.
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                MiniButton {
                    text: qsTr("←  Atrás")
                    enabled: office.canGoUp
                    opacity: enabled ? 1 : 0.45
                    onClicked: office.goUp()
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 36

                    AppTextField {
                        id: searchField
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(460, parent.width)
                        height: parent.height
                        leftPadding: 34
                        placeholderText: qsTr("Buscar archivos o carpetas...")
                        text: office.filter
                        onTextChanged: office.filter = text
                    }

                    Text {
                        anchors.left: searchField.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: searchField.verticalCenter
                        text: "🔍"
                        font.pixelSize: 13
                        opacity: 0.75
                    }
                }

                MiniButton {
                    text: qsTr("📁  Cambiar carpeta raíz")
                    onClicked: root.requestChooseRoot()
                }
            }

            // Acciones y ruta actual / migas de pan
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                MiniButton {
                    text: qsTr("↻  Actualizar")
                    onClicked: office.refresh()
                }

                MiniButton {
                    text: qsTr("⌂  Inicio")
                    onClicked: office.goHome()
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: 10
                    color: Theme.celda
                    border.width: 1.2
                    border.color: Theme.celdaBorde

                    Flickable {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        clip: true
                        contentWidth: breadcrumbRow.implicitWidth
                        contentHeight: height
                        boundsBehavior: Flickable.StopAtBounds
                        flickableDirection: Flickable.HorizontalFlick

                        RowLayout {
                            id: breadcrumbRow
                            height: parent.height
                            spacing: 2

                            Repeater {
                                model: office.breadcrumb

                                delegate: RowLayout {
                                    required property var modelData
                                    required property int index
                                    spacing: 2

                                    Text {
                                        visible: index > 0
                                        text: "/"
                                        color: Theme.textoTenue
                                        font.pixelSize: 12
                                    }

                                    Text {
                                        text: modelData.name
                                        color: index === office.breadcrumb.length - 1
                                               ? Theme.texto : Theme.primario
                                        font.pixelSize: 12
                                        font.weight: index === office.breadcrumb.length - 1
                                                     ? Font.DemiBold : Font.Normal
                                        font.underline: breadMouse.containsMouse
                                                       && index !== office.breadcrumb.length - 1

                                        MouseArea {
                                            id: breadMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: index !== office.breadcrumb.length - 1
                                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: office.navigateTo(modelData.path)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                MiniButton {
                    text: qsTr("Volver al gestor")
                    primary: true
                    onClicked: root.backToGestor()
                }
            }

            // Lista
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: Theme.hoja
                border.width: 1.5
                border.color: Theme.celdaBorde

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 42
                        color: Theme.tituloFondo
                        radius: 12

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            Text {
                                Layout.fillWidth: true
                                text: qsTr("Nombre")
                                color: Theme.tituloTexto
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }

                            Text {
                                Layout.preferredWidth: 100
                                text: qsTr("Tamaño")
                                color: Theme.tituloTexto
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Text {
                                Layout.preferredWidth: 232
                                text: qsTr("Acciones")
                                color: Theme.tituloTexto
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }

                    ListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: office
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        delegate: Item {
                            required property int index
                            required property string name
                            required property bool isDir
                            required property string sizeText
                            required property string badgeText
                            required property string badgeColor

                            width: list.width
                            height: 54

                            Rectangle {
                                anchors.fill: parent
                                color: rowMouse.containsMouse ? Theme.celdaHover
                                                              : (index % 2 === 0 ? Theme.hoja
                                                                                 : Theme.celda)

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    height: 1
                                    color: Qt.rgba(Theme.celdaBorde.r, Theme.celdaBorde.g,
                                                   Theme.celdaBorde.b, 0.65)
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: office.openIndex(index)
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 12

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Rectangle {
                                        implicitWidth: 36
                                        implicitHeight: 36
                                        radius: 9
                                        color: Qt.rgba(badgeColor.r, badgeColor.g,
                                                       badgeColor.b, 0.13)
                                        border.width: 1
                                        border.color: Qt.rgba(badgeColor.r, badgeColor.g,
                                                              badgeColor.b, 0.38)

                                        Text {
                                            anchors.centerIn: parent
                                            text: isDir ? "📁" : badgeText
                                            color: badgeColor
                                            font.pixelSize: isDir ? 20 : (badgeText.length > 3 ? 9 : 11)
                                            font.weight: Font.Bold
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: name
                                        color: Theme.texto
                                        font.pixelSize: 13
                                        font.weight: isDir ? Font.DemiBold : Font.Normal
                                        elide: Text.ElideMiddle
                                    }
                                }

                                Text {
                                    Layout.preferredWidth: 100
                                    text: sizeText
                                    color: Theme.textoTenue
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                RowLayout {
                                    Layout.preferredWidth: 232
                                    spacing: 6
                                    layoutDirection: Qt.RightToLeft

                                    MiniButton {
                                        text: qsTr("Abrir")
                                        primary: true
                                        onClicked: office.openIndex(index)
                                    }

                                    MiniButton {
                                        visible: !isDir
                                        text: qsTr("Ubicación")
                                        onClicked: office.revealIndex(index)
                                    }

                                    MiniButton {
                                        visible: !isDir
                                        text: qsTr("Copia")
                                        onClicked: {
                                            root.pendingCopyRow = index
                                            root.pendingCopyName = name
                                            saveCopyDialog.currentFile = name
                                            saveCopyDialog.open()
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: office.count === 0
                        text: office.filter.length > 0
                              ? qsTr("No hay resultados para la búsqueda.")
                              : qsTr("Esta carpeta está vacía.")
                        color: Theme.textoTenue
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        height: visible ? 64 : 0
                    }
                }
            }

            // Pie
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: qsTr("%1 elemento(s)").arg(office.count)
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: qsTr("GESTOR DE ARCHIVOS · Juan Miguel Martin")
                    color: Theme.textoTenue
                    font.pixelSize: 11
                }
            }
        }
    }

    FileDialog {
        id: saveCopyDialog
        title: qsTr("Guardar una copia del archivo")
        fileMode: FileDialog.SaveFile
        defaultSuffix: ""
        onAccepted: {
            if (root.pendingCopyRow >= 0)
                office.saveCopyIndex(root.pendingCopyRow, selectedFile)
            root.pendingCopyRow = -1
        }
        onRejected: root.pendingCopyRow = -1
    }
}
