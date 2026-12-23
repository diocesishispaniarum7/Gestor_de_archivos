import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Popup {
    id: editPanel

    signal editRequested(int index)

    width: Math.min(720, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(570, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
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
        width: editPanel.availableWidth
        height: editPanel.availableHeight
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 16
            Layout.topMargin: 18
            Layout.bottomMargin: 12
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                Text {
                    text: qsTr("ELEGIR BOTÓN PARA EDITAR · HOJA %1").arg(gestor.activeSheet + 1)
                    color: Theme.tituloTexto
                    font.pixelSize: 17
                    font.weight: Font.Bold
                    font.letterSpacing: 0.5
                }

                Text {
                    text: qsTr("Los botones con punto verde ya tienen un marcador configurado.")
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }
            }

            MiniButton {
                text: qsTr("REORDENAR A-Z")
                onClicked: gestor.reorderActiveSheet()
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
            Layout.bottomMargin: 18
            clip: true
            contentWidth: width
            contentHeight: chips.implicitHeight
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            GridLayout {
                id: chips
                width: parent.width - 4
                columns: 6
                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: gestor.model

                    delegate: Rectangle {
                        id: chip
                        required property int index
                        required property bool configured
                        required property string label
                        required property int number

                        Layout.fillWidth: true
                        Layout.preferredHeight: 62
                        radius: 11
                        color: configured ? Theme.chipConfigFondo : Theme.chipFondo
                        border.width: chipMouse.containsMouse ? 2 : 1.4
                        border.color: chipMouse.containsMouse ? Theme.chipConfigBorde : Theme.chipBorde

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width - 10
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: chip.number
                                color: chip.configured ? Theme.chipConfigTexto : Theme.chipTexto
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Text {
                                Layout.fillWidth: true
                                text: chip.configured ? chip.label : qsTr("vacío")
                                color: Theme.textoTenue
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                visible: chip.configured
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: 6
                                implicitHeight: 6
                                radius: 3
                                color: Theme.exito
                            }
                        }

                        MouseArea {
                            id: chipMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: editPanel.editRequested(chip.index)
                        }
                    }
                }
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

            Text {
                Layout.fillWidth: true
                text: qsTr("Edita los botones que quieras; cierra esta ventana al terminar.")
                color: Theme.textoTenue
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }

            AppButton {
                text: qsTr("CERRAR")
                primary: true
                implicitWidth: 110
                onClicked: editPanel.close()
            }
        }
    }
}
