import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Popup {
    id: agendaDialog

    property int pendingDeleteRow: -1
    property string pendingDeleteName: ""

    readonly property bool empty: agenda.count === 0
    readonly property bool noResults: !empty && agenda.groupCount === 0

    // Columnas fijas para que todos los teléfonos queden alineados.
    readonly property int phoneColumnWidth: 170
    readonly property int actionsColumnWidth: 292

    width: Math.min(900, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(720, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    onOpened: searchField.text = agenda.filter
    onClosed: {
        agenda.filter = ""
        searchField.text = ""
    }

    background: Rectangle {
        color: Theme.panel
        radius: 24
        border.width: 2
        border.color: Theme.panelBorde
    }

    contentItem: DialogFrame {
        title: qsTr("AGENDA DE CONTACTOS")
        subtitle: agenda.count === 0
                  ? qsTr("Todavía no hay contactos. Añade uno o importa una agenda guardada.")
                  : qsTr("%1 contacto(s) en %2 empresa(s)")
                    .arg(agenda.model.count).arg(agenda.groupCount)
        onCloseRequested: agendaDialog.close()

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 42
            radius: 11
            color: Theme.celda
            border.width: 1.5
            border.color: Theme.celdaBorde

            AppTextField {
                id: searchField
                anchors.fill: parent
                leftPadding: 36
                placeholderText: qsTr("Buscar por empresa, persona, teléfono o correo...")
                onTextChanged: agenda.filter = text
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 13
                anchors.verticalCenter: parent.verticalCenter
                text: "🔍"
                font.pixelSize: 14
                opacity: 0.75
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: qsTr("Contactos agrupados por empresa")
                color: Theme.textoTenue
                font.pixelSize: 11
                elide: Text.ElideRight
            }

            MiniButton {
                text: qsTr("PLEGAR TODO")
                enabled: agenda.groupCount > 0
                opacity: enabled ? 1 : 0.45
                onClicked: agenda.collapseAll()
            }

            MiniButton {
                text: qsTr("DESPLEGAR TODO")
                enabled: agenda.groupCount > 0
                opacity: enabled ? 1 : 0.45
                onClicked: agenda.expandAll()
            }
        }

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
                    implicitHeight: 40
                    color: Theme.tituloFondo
                    radius: 12

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Contacto")
                            color: Theme.tituloTexto
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }

                        Text {
                            Layout.preferredWidth: agendaDialog.phoneColumnWidth
                            Layout.minimumWidth: agendaDialog.phoneColumnWidth
                            Layout.maximumWidth: agendaDialog.phoneColumnWidth
                            text: qsTr("Teléfono")
                            color: Theme.tituloTexto
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }

                        Text {
                            Layout.preferredWidth: agendaDialog.actionsColumnWidth
                            Layout.minimumWidth: agendaDialog.actionsColumnWidth
                            Layout.maximumWidth: agendaDialog.actionsColumnWidth
                            text: qsTr("Acciones")
                            color: Theme.tituloTexto
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }

                ListView {
                    id: contactList
                    objectName: "agendaContactList"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: agenda.model
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    delegate: Item {
                        id: rowItem

                        required property int index
                        required property bool isGroup
                        required property string groupKey
                        required property string company
                        required property string companyValue
                        required property string person
                        required property string phone
                        required property string phone2
                        required property string email
                        required property int entryIndex
                        required property int contactCount
                        required property int contactTotal
                        required property bool collapsed

                        width: contactList.width
                        height: isGroup ? 38 : 48

                        // ---------- Cabecera de empresa ----------
                        Rectangle {
                            anchors.fill: parent
                            visible: rowItem.isGroup
                            color: groupMouse.containsMouse ? Theme.celdaHover : Theme.celda

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1.5
                                color: Theme.celdaBorde
                            }

                            MouseArea {
                                id: groupMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: agenda.toggleGroup(rowItem.groupKey)
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    text: rowItem.collapsed ? "▸" : "▾"
                                    color: Theme.tituloTexto
                                    font.pixelSize: 15
                                    font.weight: Font.Bold
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: rowItem.company
                                    color: Theme.texto
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                }

                                Rectangle {
                                    implicitWidth: countLabel.implicitWidth + 16
                                    implicitHeight: 22
                                    radius: 11
                                    color: Theme.chipConfigFondo
                                    border.width: 1
                                    border.color: Theme.chipConfigBorde

                                    Text {
                                        id: countLabel
                                        anchors.centerIn: parent
                                        text: rowItem.contactCount === rowItem.contactTotal
                                              ? rowItem.contactCount
                                              : qsTr("%1 de %2")
                                                .arg(rowItem.contactCount).arg(rowItem.contactTotal)
                                        color: Theme.tituloTexto
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }

                                MiniButton {
                                    text: qsTr("+ CONTACTO")
                                    onClicked: contactEditor.openFor(-1, rowItem.companyValue)
                                }
                            }
                        }

                        // ---------- Fila de contacto ----------
                        Rectangle {
                            anchors.fill: parent
                            visible: !rowItem.isGroup
                            color: contactMouse.containsMouse ? Theme.celdaHover
                                                              : (rowItem.index % 2 === 0 ? Theme.hoja
                                                                                         : Theme.celda)

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: Qt.rgba(Theme.celdaBorde.r, Theme.celdaBorde.g,
                                               Theme.celdaBorde.b, 0.65)
                            }

                            MouseArea {
                                id: contactMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: contactEditor.openFor(rowItem.entryIndex)
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 12

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredWidth: 0
                                    spacing: 10

                                    Rectangle {
                                        implicitWidth: 32
                                        implicitHeight: 32
                                        radius: 9
                                        color: Theme.chipConfigFondo
                                        border.width: 1
                                        border.color: Theme.chipConfigBorde

                                        Text {
                                            anchors.centerIn: parent
                                            text: "☎"
                                            color: Theme.tituloTexto
                                            font.pixelSize: 16
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1

                                        Text {
                                            Layout.fillWidth: true
                                            text: rowItem.person.length > 0
                                                  ? rowItem.person
                                                  : qsTr("Sin persona")
                                            color: Theme.texto
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            visible: rowItem.email.length > 0
                                            text: rowItem.email
                                            color: Theme.textoTenue
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.preferredWidth: agendaDialog.phoneColumnWidth
                                    Layout.minimumWidth: agendaDialog.phoneColumnWidth
                                    Layout.maximumWidth: agendaDialog.phoneColumnWidth
                                    spacing: 1

                                    Text {
                                        Layout.fillWidth: true
                                        text: rowItem.phone.length > 0
                                              ? rowItem.phone : qsTr("Sin teléfono")
                                        color: rowItem.phone.length > 0 ? Theme.texto
                                                                        : Theme.textoTenue
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        visible: rowItem.phone2.length > 0
                                        text: rowItem.phone2
                                        color: Theme.textoTenue
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                    }
                                }

                                RowLayout {
                                    Layout.preferredWidth: agendaDialog.actionsColumnWidth
                                    Layout.minimumWidth: agendaDialog.actionsColumnWidth
                                    Layout.maximumWidth: agendaDialog.actionsColumnWidth
                                    spacing: 5
                                    layoutDirection: Qt.RightToLeft

                                    MiniButton {
                                        text: qsTr("Borrar")
                                        danger: true
                                        onClicked: {
                                            agendaDialog.pendingDeleteRow = rowItem.entryIndex
                                            agendaDialog.pendingDeleteName =
                                                    rowItem.person.length > 0
                                                    ? rowItem.person : rowItem.company
                                            deleteConfirm.open()
                                        }
                                    }

                                    MiniButton {
                                        text: qsTr("Editar")
                                        onClicked: contactEditor.openFor(rowItem.entryIndex)
                                    }

                                    MiniButton {
                                        visible: rowItem.email.length > 0
                                        text: qsTr("Correo")
                                        onClicked: agenda.emailContact(rowItem.entryIndex)
                                    }

                                    MiniButton {
                                        visible: rowItem.phone.length > 0 || rowItem.phone2.length > 0
                                        text: qsTr("Llamar")
                                        primary: true
                                        onClicked: agenda.callContact(rowItem.entryIndex)
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: agenda.groupCount === 0
                    text: agendaDialog.empty
                          ? qsTr("La agenda está vacía.\nPulsa AÑADIR CONTACTO para empezar, o importa una agenda desde Ajustes → Agenda.")
                          : qsTr("No hay contactos que coincidan con la búsqueda.")
                    color: Theme.textoTenue
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    lineHeight: 1.25
                    Layout.preferredHeight: visible ? 84 : 0
                }
            }
        }

        footer: RowLayout {
            Layout.fillWidth: true
            spacing: 8

            MiniButton {
                text: qsTr("←  Volver al gestor")
                primary: true
                onClicked: agendaDialog.close()
            }

            Item { Layout.fillWidth: true }

            AppButton {
                text: qsTr("AÑADIR CONTACTO")
                iconText: "+"
                primary: true
                implicitWidth: 174
                onClicked: contactEditor.openFor(-1)
            }
        }
    }

    ContactEditor {
        id: contactEditor
    }

    Dialog {
        id: deleteConfirm
        title: qsTr("Eliminar contacto")
        modal: true
        anchors.centerIn: Overlay.overlay
        width: 420
        standardButtons: Dialog.Yes | Dialog.No
        closePolicy: Popup.CloseOnEscape

        contentItem: Text {
            width: deleteConfirm.availableWidth
            text: qsTr("¿Seguro que quieres eliminar el contacto «%1»?")
                  .arg(agendaDialog.pendingDeleteName)
            color: Theme.texto
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        onAccepted: agenda.deleteContact(agendaDialog.pendingDeleteRow)
    }
}
