import QtQuick
import QtQuick.Layouts
import Gestor_de_archivos

/* Información del programa, tecnologías utilizadas y condiciones de uso. */
SettingsPageDialog {
    id: aboutDialog

    readonly property int currentYear: new Date().getFullYear()

    title: qsTr("ACERCA DE")
    subtitle: qsTr("Versión, tecnologías utilizadas y condiciones de uso.")
    footerNote: qsTr("Programa gratuito · Sin garantía · Uso bajo tu responsabilidad")

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: heroLayout.implicitHeight + 36
        radius: 18
        color: Theme.tituloFondo
        border.width: 1
        border.color: Theme.tituloBorde

        RowLayout {
            id: heroLayout
            anchors.fill: parent
            anchors.margins: 18
            spacing: 16

            Image {
                Layout.preferredWidth: 76
                Layout.preferredHeight: 76
                Layout.alignment: Qt.AlignVCenter
                source: "qrc:/icons/gestor-de-archivos.png"
                sourceSize.width: 152
                sourceSize.height: 152
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                Text {
                    Layout.fillWidth: true
                    text: qsTr("GESTOR DE ARCHIVOS")
                    color: Theme.tituloTexto
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Versión %1 · © %2 %3")
                          .arg(appInfo.version)
                          .arg(aboutDialog.currentYear)
                          .arg(appInfo.developer)
                    color: Theme.textoTenue
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                    text: qsTr("Aplicación de escritorio para organizar marcadores, agenda de contactos y documentos de Oficina.")
                    color: Theme.textoSuave
                    font.pixelSize: 12
                    lineHeight: 1.2
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: technologyLayout.implicitHeight + 28
        radius: 14
        color: Theme.celda
        border.width: 1
        border.color: Theme.celdaBorde

        ColumnLayout {
            id: technologyLayout
            anchors.fill: parent
            anchors.margins: 14
            spacing: 9

            Text {
                Layout.fillWidth: true
                text: qsTr("TECNOLOGÍA")
                color: Theme.textoTenue
                font.pixelSize: 11
                font.weight: Font.DemiBold
                font.letterSpacing: 0.8
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("La interfaz se construye con QML sobre Qt Quick y la lógica con C++ y el framework Qt.")
                color: Theme.texto
                font.pixelSize: 12
                lineHeight: 1.2
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        qsTr("C++17"),
                        qsTr("Qt %1").arg(appInfo.qtVersion),
                        qsTr("QML · Qt Quick")
                    ]

                    delegate: Rectangle {
                        id: technologyChip
                        required property string modelData

                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: technologyChipLabel.implicitWidth + 20
                        implicitHeight: 28
                        radius: 14
                        color: Theme.chipConfigFondo
                        border.width: 1
                        border.color: Theme.chipConfigBorde

                        Text {
                            id: technologyChipLabel
                            anchors.centerIn: parent
                            text: technologyChip.modelData
                            color: Theme.chipConfigTexto
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                LinkLabel {
                    text: qsTr("Sitio de Qt")
                    url: "https://www.qt.io/"
                }

                Text {
                    text: "·"
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }

                LinkLabel {
                    text: qsTr("Documentación de QML")
                    url: "https://doc.qt.io/qt-6/qmlapplications.html"
                }
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Qt es una marca de The Qt Company Ltd. Este programa es independiente y no está afiliado a The Qt Company.")
                color: Theme.textoTenue
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: developerLayout.implicitHeight + 28
        radius: 14
        color: Theme.celda
        border.width: 1
        border.color: Theme.celdaBorde

        ColumnLayout {
            id: developerLayout
            anchors.fill: parent
            anchors.margins: 14
            spacing: 6

            Text {
                Layout.fillWidth: true
                text: qsTr("DESARROLLADOR")
                color: Theme.textoTenue
                font.pixelSize: 11
                font.weight: Font.DemiBold
                font.letterSpacing: 0.8
            }

            Text {
                Layout.fillWidth: true
                text: appInfo.developer
                color: Theme.texto
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: qsTr("Contacto:")
                    color: Theme.textoTenue
                    font.pixelSize: 12
                }

                LinkLabel {
                    text: appInfo.email
                    url: "mailto:" + appInfo.email
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: noticeLayout.implicitHeight + 28
        radius: 14
        color: Qt.rgba(Theme.aviso.r, Theme.aviso.g, Theme.aviso.b,
                       Theme.dark ? 0.14 : 0.10)
        border.width: 1
        border.color: Qt.rgba(Theme.aviso.r, Theme.aviso.g, Theme.aviso.b, 0.45)

        RowLayout {
            id: noticeLayout
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            Text {
                text: "⚠"
                color: Theme.aviso
                font.pixelSize: 24
                Layout.alignment: Qt.AlignTop
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    Layout.fillWidth: true
                    text: qsTr("PROGRAMA GRATUITO · SIN GARANTÍA")
                    color: Theme.aviso
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 0.6
                }

                Text {
                    Layout.fillWidth: true
                    text: qsTr("El programa se ofrece tal cual, sin garantía de ningún tipo. El autor no se hace responsable de fallos, pérdidas de datos o daños derivados de su uso. El uso del programa es responsabilidad exclusiva del usuario.")
                    color: Theme.textoSuave
                    font.pixelSize: 12
                    lineHeight: 1.25
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.celdaBorde
    }

    Text {
        Layout.fillWidth: true
        text: qsTr("Datos guardados en: %1").arg(appInfo.dataLocation)
        color: Theme.textoTenue
        font.pixelSize: 10
        wrapMode: Text.WrapAnywhere
    }

    Text {
        Layout.fillWidth: true
        text: appInfo.portableActive
              ? qsTr("Modo portable · configuración en config.ini · sin registro de Windows")
              : qsTr("Modo usuario · configuración en config.ini · sin registro de Windows")
        color: Theme.textoTenue
        font.pixelSize: 10
        wrapMode: Text.WordWrap
    }
}
