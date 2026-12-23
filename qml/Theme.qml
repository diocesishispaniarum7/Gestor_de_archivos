pragma Singleton

import QtQuick
import QtQuick.Controls.Basic

QtObject {
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark

    readonly property color fondo: dark ? "#12181f" : "#e6e9ef"
    readonly property color hoja: dark ? "#1e2732" : "#ffffff"
    readonly property color hojaBorde: dark ? "#2e3a48" : "#d0d7e0"
    readonly property color hojaApilada1: dark ? "#1a222c" : "#f4f7fc"
    readonly property color hojaApilada2: dark ? "#161d26" : "#eaeff7"

    readonly property color linea: dark ? "#3c4f62" : "#1e3a5f"
    readonly property color tituloFondo: dark ? "#283544" : "#f0f4fa"
    readonly property color tituloBorde: dark ? "#3c4f62" : "#b8c9dd"
    readonly property color tituloTexto: dark ? "#c0d4ec" : "#1e3a5f"
    readonly property color subtitulo: dark ? "#e0e9f5" : "#0b1e2e"

    readonly property color celda: dark ? "#253140" : "#f8faff"
    readonly property color celdaBorde: dark ? "#3d5065" : "#cbd8e9"
    readonly property color celdaConfig: dark ? "#283544" : "#f0f4fa"
    readonly property color celdaHover: dark ? "#2d3d4f" : "#e8f0ff"
    readonly property color celdaHoverBorde: dark ? "#4a5f75" : "#8ba3d1"

    readonly property color texto: dark ? "#d4e0f0" : "#1a2e44"
    readonly property color textoSuave: dark ? "#8ba3d1" : "#5a6b7d"
    readonly property color textoTenue: dark ? "#7b8a9c" : "#8a9bb0"

    readonly property color numeroFondo: dark ? "#d91e2732" : "#d9ffffff"
    readonly property color numeroBorde: dark ? "#3d5065" : "#cbd8e9"
    readonly property color numeroTexto: dark ? "#8ba3d1" : "#5a6b7d"
    readonly property color numeroConfigFondo: dark ? "#35516f" : "#dbe7ff"
    readonly property color numeroConfigBorde: dark ? "#4a72a0" : "#8ba3d1"
    readonly property color numeroConfigTexto: dark ? "#e0e9f5" : "#1e3a5f"

    readonly property color primario: dark ? "#35516f" : "#1e3a5f"
    readonly property color primarioBorde: dark ? "#4a72a0" : "#1e3a5f"
    readonly property color primarioHover: dark ? "#42638a" : "#2b4b72"
    readonly property color primarioTexto: dark ? "#e0e9f5" : "#ffffff"

    readonly property color secundarioFondo: dark ? "#253140" : "#f8faff"
    readonly property color secundarioBorde: dark ? "#3d5065" : "#cbd8e9"
    readonly property color secundarioHover: dark ? "#2d3d4f" : "#e8f0ff"

    readonly property color panel: dark ? "#1e2732" : "#ffffff"
    readonly property color panelBorde: dark ? "#2e3a48" : "#cbd8e9"

    readonly property color chipFondo: dark ? "#253140" : "#f8faff"
    readonly property color chipBorde: dark ? "#3d5065" : "#cbd8e9"
    readonly property color chipTexto: dark ? "#a8bdd6" : "#4a5f7a"
    readonly property color chipConfigFondo: dark ? "#283544" : "#e6eeff"
    readonly property color chipConfigBorde: dark ? "#4a72a0" : "#8ba3d1"
    readonly property color chipConfigTexto: dark ? "#c0d4ec" : "#1e3a5f"

    readonly property color entradaFondo: dark ? "#253140" : "#f8faff"
    readonly property color entradaBorde: dark ? "#3d5065" : "#cbd8e9"
    readonly property color entradaTexto: dark ? "#d4e0f0" : "#1a2e44"
    readonly property color entradaFocoFondo: dark ? "#2d3d4f" : "#ffffff"
    readonly property color entradaFocoBorde: dark ? "#4a72a0" : "#1e3a5f"

    readonly property color exito: dark ? "#4ade80" : "#16a34a"
    readonly property color peligro: dark ? "#f87171" : "#dc2626"
    readonly property color aviso: dark ? "#fbbf24" : "#b45309"
}
