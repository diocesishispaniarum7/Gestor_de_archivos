import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Gestor_de_archivos

Popup {
    id: contactEditor

    property int row: -1
    readonly property bool editing: row >= 0

    width: Math.min(560, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(620, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    function openFor(index, presetCompany) {
        row = index
        const contact = index >= 0 ? agenda.contact(index) : ({})
        companyField.text = contact.company || presetCompany || ""
        personField.text = contact.person || ""
        phoneField.text = contact.phone || ""
        phone2Field.text = contact.phone2 || ""
        emailField.text = contact.email || ""
        errorLabel.text = ""
        open()
        if (index < 0 && companyField.text.length > 0)
            personField.forceActiveFocus()
        else
            companyField.forceActiveFocus()
    }

    function save() {
        const result = agenda.saveContact(row,
                                          companyField.text,
                                          personField.text,
                                          phoneField.text,
                                          phone2Field.text,
                                          emailField.text)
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

    contentItem: DialogFrame {
        title: contactEditor.editing ? qsTr("EDITAR CONTACTO") : qsTr("NUEVO CONTACTO")
        subtitle: qsTr("Agenda telefónica del gestor")
        onCloseRequested: contactEditor.close()

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: qsTr("Empresa")
                    color: Theme.texto
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                AppTextField {
                    id: companyField
                    Layout.fillWidth: true
                    placeholderText: qsTr("Ej.: Aigües Salou-Sorea")
                    onAccepted: contactEditor.save()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: qsTr("Persona de contacto")
                    color: Theme.texto
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                AppTextField {
                    id: personField
                    Layout.fillWidth: true
                    placeholderText: qsTr("Ej.: Oficina, Recepción, Juan...")
                    onAccepted: contactEditor.save()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("Teléfono")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    AppTextField {
                        id: phoneField
                        Layout.fillWidth: true
                        placeholderText: qsTr("Teléfono principal")
                        inputMethodHints: Qt.ImhDialableCharactersOnly
                        onAccepted: contactEditor.save()
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("Teléfono 2 (opcional)")
                        color: Theme.texto
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    AppTextField {
                        id: phone2Field
                        Layout.fillWidth: true
                        placeholderText: qsTr("Teléfono alternativo")
                        inputMethodHints: Qt.ImhDialableCharactersOnly
                        onAccepted: contactEditor.save()
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: qsTr("Correo electrónico (opcional)")
                    color: Theme.texto
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                AppTextField {
                    id: emailField
                    Layout.fillWidth: true
                    placeholderText: "correo@ejemplo.com"
                    inputMethodHints: Qt.ImhEmailCharactersOnly
                    onAccepted: contactEditor.save()
                }
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Puedes dejar el teléfono vacío si solo quieres guardar el correo. Al menos la empresa o la persona deben estar rellenas.")
                color: Theme.textoTenue
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }

            Text {
                id: errorLabel
                Layout.fillWidth: true
                visible: text.length > 0
                color: Theme.peligro
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }

        footer: RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Item { Layout.fillWidth: true }

            AppButton {
                text: qsTr("CANCELAR")
                implicitWidth: 120
                onClicked: contactEditor.close()
            }

            AppButton {
                text: qsTr("GUARDAR")
                primary: true
                implicitWidth: 130
                onClicked: contactEditor.save()
            }
        }
    }
}
