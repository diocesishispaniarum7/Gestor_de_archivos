# Gestor de Archivos

Aplicación de escritorio para organizar un tablero de marcadores, una agenda de contactos y un explorador de documentos de oficina. Está pensada para uso local, con una puesta en marcha sencilla y sin depender de servicios externos.

## Qué incluye

- **Tablero de marcadores**: 3 hojas × 24 botones (72 en total).
- **Edición de marcadores**: iconos predefinidos, emoji o URL de imagen, enlaces `http://` / `https://` y rutas locales de archivos o carpetas.
- **Abrir con la aplicación del sistema**: navegador, visor de PDF, LibreOffice, explorador de archivos, etc.
- **Agenda de contactos**: empresa, persona, teléfonos y correo, con búsqueda, edición, borrado e importación/exportación en JSON.
- **Oficina**: explorador de archivos con migas de pan, búsqueda, apertura, "mostrar ubicación" y "guardar copia".
- **Ajustes**: nombre de la empresa, carpeta raíz de Oficina, importación/exportación y reinicio completo.
- **Tema claro/oscuro automático** según el sistema.

## Primera puesta en marcha

En una instalación nueva, el tablero y la agenda aparecen vacíos. La aplicación incluye marcadores de ejemplo neutros y permite:

- importar marcadores desde un archivo `.json`;
- importar una agenda de contactos;
- elegir la carpeta raíz de Oficina;
- empezar en blanco.

No se importan automáticamente contactos ni datos antiguos: el usuario decide qué cargar.

## Tecnologías

- C++17
- Qt 6 (Quick, QuickControls2, QuickDialogs2, Gui)
- QML para la interfaz
- CMake

## Requisitos

- Qt 6.5 o superior
- CMake 3.21 o superior
- Compilador C++17 (GCC, Clang o MSVC)
- Ninja (opcional, recomendado)

En Fedora, por ejemplo:

```bash
sudo dnf install qt6-qtdeclarative-devel qt6-qtbase-devel cmake ninja-build gcc-c++
```

## Compilar y ejecutar

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/appGestor_de_archivos
```

Si no usas Ninja, omite `-G Ninja`.

## Datos

Los datos se guardan localmente en el equipo del usuario (configuración, marcadores y agenda). Puedes exportarlos e importarlos desde la propia aplicación.

## Licencia

Este proyecto se distribuye bajo la licencia MIT. Consulta el archivo [LICENSE](LICENSE).

## Autor y contacto

- Autor: Juan Miguel Martin
- Contacto: diocesis.hispaniarum7@gmail.com
