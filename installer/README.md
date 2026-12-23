# Instalador y desinstalador de Windows

## Instalador con NSIS (recomendado)

`gestor-de-archivos.nsi` genera el instalador que se distribuye en
`dist/Gestor_de_archivos-1.0.0-win64-setup.exe`.

El instalador:

- copia la aplicación a `C:\Program Files\Gestor de Archivos`;
- crea el icono **Gestor de Archivos** en el escritorio común y el acceso
  **Inicio → Oficina → Gestor de Archivos** para todos los usuarios;
- registra la aplicación en **Aplicaciones instaladas**;
- instala un desinstalador propio (`uninstall.exe`) y conserva los datos del
  usuario en `%APPDATA%\Gestor de archivos` salvo que se pida borrarlos;
- comprueba si la aplicación está abierta antes de instalar o desinstalar;
- admite `/S` para instalación silenciosa, como exige la Microsoft Store en
  la vía MSI/EXE.

Compilar en Windows 11:

```powershell
powershell -ExecutionPolicy Bypass -File packaging\build_windows_installer.ps1
```

Requiere NSIS (`winget install -e --id NSIS.NSIS`).

Compilar en Linux con `makensis`:

```bash
./packaging/build_windows_installer.sh
```

El script toma la versión de `CMakeLists.txt` y la carpeta desplegada
`dist/Gestor_de_archivos-<versión>-win64`. Para cambiar el origen:

```bash
makensis -DAPP_VERSION=1.0.0 \
  -DSOURCE_DIR=/ruta/a/Gestor_de_archivos-1.0.0-win64 \
  installer/gestor-de-archivos.nsi
```

El instalador no firma nada. Para subirlo a la Store por la vía MSI/EXE hay
que firmarlo, junto con todos los `.exe` y `.dll` del programa, con un
certificado de confianza. `packaging/build_windows_installer.ps1` admite
`-SignPfx` y `-SignPassword` para hacerlo. Para la vía MSIX, consulta
[`../store/README.md`](../store/README.md).

## Desinstalador de la carpeta portable

`uninstall.exe` es un desinstalador mínimo y autónomo (no usa Qt) que se
distribuye junto a la aplicación portable. Solo es necesario si se usa la
carpeta portable; el instalador de NSIS ya incluye su propio desinstalador.

### Qué hace

1. Comprueba que `appGestor_de_archivos.exe` no esté en ejecución.
2. Detecta si la copia está en modo portable (`portable.txt` o carpeta `datos`).
3. Pide confirmación.
4. En modo usuario pregunta si se quieren borrar también los datos:
   - marcadores, agenda y `config.ini` en
     `%APPDATA%\Gestor de archivos`;
   - caché en `%LOCALAPPDATA%\Gestor de archivos`;
   - restos de la carpeta antigua
     `%APPDATA%\Juan Miguel Martin\Gestor de archivos` y su caché;
   - claves antiguas en
     `HKEY_CURRENT_USER\Software\Juan Miguel Martin\Gestor de archivos`
     (solo si existieran de versiones anteriores; la aplicación actual ya no
     escribe en el registro).
5. En modo portable elimina el programa y la carpeta `datos` completa.
6. Programa la eliminación de la carpeta del programa y se cierra.

### Compilar

Desde la raíz del proyecto, con el toolchain MinGW de Fedora:

```bash
x86_64-w64-mingw32-windres -I assets/app -O coff \
  installer/uninstall.rc -o /tmp/uninstall_res.o

x86_64-w64-mingw32-g++ -std=c++17 -O2 -municode -mwindows \
  -static -static-libgcc -static-libstdc++ \
  installer/uninstall.cpp /tmp/uninstall_res.o \
  -o uninstall.exe \
  -lshell32 -ladvapi32 -luser32 -lole32

x86_64-w64-mingw32-strip uninstall.exe
```

El resultado solo depende de DLLs del sistema (`KERNEL32`, `USER32`,
`ADVAPI32`, `SHELL32` y `msvcrt`), así que funciona aunque falten las DLLs de
Qt o el propio ejecutable principal.
