#!/usr/bin/env bash
# Genera un AppImage de Gestor de archivos para Linux x86_64.
#
# Uso:
#   ./packaging/build_appimage.sh
#
# La primera vez descarga linuxdeploy, linuxdeploy-plugin-qt, appimagetool y
# patchelf en build/appimage-tools. Después reutiliza esas herramientas.
# Requiere: cmake, ninja (o el generador ya configurado), Qt 6, curl, python3.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${ROOT}/build/Desktop_Release"
WORK_DIR="${ROOT}/build/appimage"
TOOLS_DIR="${WORK_DIR}/tools"
APPDIR="${WORK_DIR}/AppDir"
QML_SRC="${WORK_DIR}/qml-src"
DIST_DIR="${ROOT}/dist"

VERSION="$(sed -n 's/^project(.* VERSION \([0-9][0-9.]*\).*/\1/p' "${ROOT}/CMakeLists.txt" | head -n1)"
VERSION="${VERSION:-1.0.0}"

log() { printf '%s\n' "==> $*"; }

download() {
    local url="$1"
    local target="$2"
    log "Descargando $(basename "${target}")"
    curl -fsSL "${url}" -o "${target}.part"
    mv "${target}.part" "${target}"
    chmod +x "${target}"
}

ensure_tools() {
    mkdir -p "${TOOLS_DIR}"

    if [[ ! -x "${TOOLS_DIR}/linuxdeploy.AppImage" ]]; then
        download "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage" \
                 "${TOOLS_DIR}/linuxdeploy.AppImage"
    fi

    if [[ ! -x "${TOOLS_DIR}/linuxdeploy-plugin-qt.AppImage" ]]; then
        download "https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage" \
                 "${TOOLS_DIR}/linuxdeploy-plugin-qt.AppImage"
    fi

    if [[ ! -x "${TOOLS_DIR}/appimagetool.AppImage" ]]; then
        download "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" \
                 "${TOOLS_DIR}/appimagetool.AppImage"
    fi

    ln -sf linuxdeploy.AppImage "${TOOLS_DIR}/linuxdeploy"
    ln -sf linuxdeploy-plugin-qt.AppImage "${TOOLS_DIR}/linuxdeploy-plugin-qt"
    ln -sf appimagetool.AppImage "${TOOLS_DIR}/appimagetool"

    if ! command -v patchelf >/dev/null 2>&1; then
        if [[ ! -x "${TOOLS_DIR}/patchelf/bin/patchelf" ]]; then
            log "Instalando patchelf local en ${TOOLS_DIR}/patchelf"
            python3 -m pip install --quiet --no-deps --target "${TOOLS_DIR}/patchelf" patchelf
        fi
    fi
}

qmake_binary() {
    if command -v qmake6 >/dev/null 2>&1; then
        command -v qmake6
    elif command -v qmake >/dev/null 2>&1; then
        command -v qmake
    else
        printf 'No se encontró qmake6 ni qmake. Instala Qt 6.\n' >&2
        exit 1
    fi
}

log "Compilando versión Release"
cmake -S "${ROOT}" -B "${BUILD_DIR}" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "${BUILD_DIR}" -j"$(nproc)"

ensure_tools

log "Preparando AppDir"
rm -rf "${WORK_DIR}/AppDir" "${QML_SRC}"
mkdir -p "${APPDIR}/usr/bin" "${QML_SRC}/qml"

cp "${BUILD_DIR}/appGestor_de_archivos" "${APPDIR}/usr/bin/"

# Se copian solo los QML de la aplicación para que el escáner de imports no
# recorra build/ ni otros directorios auxiliares.
cp "${ROOT}/Main.qml" "${QML_SRC}/"
cp "${ROOT}"/qml/*.qml "${QML_SRC}/qml/"

export PATH="${TOOLS_DIR}:${TOOLS_DIR}/patchelf/bin:${PATH}"
export NO_STRIP=1
export QMAKE="$(qmake_binary)"
export QML_SOURCES_PATHS="${QML_SRC}"
export EXTRA_PLATFORM_PLUGINS="libqoffscreen.so;libqwayland.so"
export ARCH=x86_64
export VERSION

log "Desplegando Qt"
cd "${WORK_DIR}"
rm -f ./*.AppImage
linuxdeploy \
    --appdir "${APPDIR}" \
    --executable "${APPDIR}/usr/bin/appGestor_de_archivos" \
    --desktop-file "${ROOT}/assets/app/gestor-de-archivos.desktop" \
    --icon-file "${ROOT}/assets/app/icons/hicolor/512x512/apps/gestor-de-archivos.png" \
    --icon-filename gestor-de-archivos \
    --plugin qt

# linuxdeploy no detecta los plugins de integración de búfer de Wayland.
# Sin libqt-plugin-wayland-egl.so, Qt Quick no puede crear el contexto OpenGL
# en una sesión Wayland y la aplicación aborta al mostrar la ventana.
QT_PLUGINS_DIR="$("$(qmake_binary)" -query QT_INSTALL_PLUGINS)"
WAYLAND_BUFFER_PLUGINS="${QT_PLUGINS_DIR}/wayland-graphics-integration-client"
if [[ -d "${WAYLAND_BUFFER_PLUGINS}" ]]; then
    log "Añadiendo integración de búfer de Wayland"
    mkdir -p "${APPDIR}/usr/plugins/wayland-graphics-integration-client"
    cp -a "${WAYLAND_BUFFER_PLUGINS}/." \
          "${APPDIR}/usr/plugins/wayland-graphics-integration-client/"
else
    printf 'Aviso: no se encontró %s; el AppImage podría fallar en Wayland.\n' \
           "${WAYLAND_BUFFER_PLUGINS}" >&2
fi

log "Empaquetando AppImage"
GENERATED="${WORK_DIR}/Gestor_de_archivos-${VERSION}-x86_64.AppImage"
rm -f "${GENERATED}"
appimagetool "${APPDIR}" "${GENERATED}"

if [[ ! -f "${GENERATED}" ]]; then
    printf 'No se generó ningún AppImage.\n' >&2
    exit 1
fi

mkdir -p "${DIST_DIR}"
OUTPUT="${DIST_DIR}/Gestor_de_archivos-${VERSION}-x86_64.AppImage"
cp -f "${GENERATED}" "${OUTPUT}"
chmod +x "${OUTPUT}"

log "AppImage creado: ${OUTPUT}"
sha256sum "${OUTPUT}"
