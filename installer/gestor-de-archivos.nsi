/*
 * Instalador de Windows para Gestor de Archivos.
 *
 * Instala la aplicación en Program Files, crea un acceso directo en el
 * escritorio y otro en el menú Inicio dentro de la carpeta "Oficina".
 *
 * Compilar desde la raíz del proyecto:
 *   makensis -DAPP_VERSION=1.0.0 installer/gestor-de-archivos.nsi
 *
 * El instalador admite instalación silenciosa (/S), tal como exige la
 * Microsoft Store para la vía de envío MSI/EXE.
 */

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"

; ---------------------------------------------------------------------------
; Datos de la aplicación
; ---------------------------------------------------------------------------

!ifndef APP_VERSION
  !define APP_VERSION "1.0.0"
!endif

; NSIS resuelve las rutas de compilación relativas a la carpeta del script.
!define PROJECT_DIR ".."

!ifndef SOURCE_DIR
  !define SOURCE_DIR "${PROJECT_DIR}/dist/Gestor_de_archivos-${APP_VERSION}-win64"
!endif

!define APP_NAME        "Gestor de Archivos"
!define APP_EXE         "appGestor_de_archivos.exe"
!define APP_PUBLISHER   "Juan Miguel Martin"
!define APP_CONTACT     "diocesis.hispaniarum7@gmail.com"
!define APP_REG_KEY     "Software\Microsoft\Windows\CurrentVersion\Uninstall\GestorDeArchivos"
!define APP_SHORTCUT    "Gestor de Archivos"
!define APP_MENU_FOLDER "Oficina"

; ---------------------------------------------------------------------------
; Configuración general
; ---------------------------------------------------------------------------

Name "${APP_NAME}"
OutFile "${PROJECT_DIR}/dist/Gestor_de_archivos-${APP_VERSION}-win64-setup.exe"
InstallDir "$PROGRAMFILES64\Gestor de Archivos"

; Program Files requiere permisos de administrador. La tienda permite el
; diálogo de UAC durante la instalación.
RequestExecutionLevel admin

Unicode true
SetCompressor /SOLID lzma
SetCompressorDictSize 64
SetDatablockOptimize on
CRCCheck on
XPStyle on

VIProductVersion "${APP_VERSION}.0"
VIAddVersionKey /LANG=1034 "ProductName"      "${APP_NAME}"
VIAddVersionKey /LANG=1034 "ProductVersion"   "${APP_VERSION}"
VIAddVersionKey /LANG=1034 "FileVersion"      "${APP_VERSION}"
VIAddVersionKey /LANG=1034 "CompanyName"      "${APP_PUBLISHER}"
VIAddVersionKey /LANG=1034 "FileDescription"  "Instalador de ${APP_NAME}"
VIAddVersionKey /LANG=1034 "LegalCopyright"   "© ${APP_PUBLISHER}"

; ---------------------------------------------------------------------------
; Interfaz del instalador
; ---------------------------------------------------------------------------

!define MUI_ABORTWARNING
!define MUI_ICON   "${PROJECT_DIR}/assets/app/gestor-de-archivos.ico"
!define MUI_UNICON "${PROJECT_DIR}/assets/app/gestor-de-archivos.ico"

!define MUI_WELCOMEPAGE_TITLE "Instalar ${APP_NAME}"
!define MUI_WELCOMEPAGE_TEXT "Este asistente instalará ${APP_NAME} en Program Files.$\r$\n$\r$\nSe creará un acceso directo en el escritorio y otro en el menú Inicio, dentro de la carpeta «${APP_MENU_FOLDER}».$\r$\n$\r$\nLos datos de la aplicación (marcadores, agenda y configuración) se guardan en la carpeta de usuario, como en cualquier aplicación instalada."

!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Iniciar ${APP_NAME}"

!define MUI_FINISHPAGE_SHOWREADME "$INSTDIR\LEEME.txt"
!define MUI_FINISHPAGE_SHOWREADME_TEXT "Ver información de la aplicación"
!define MUI_FINISHPAGE_SHOWREADME_NOTCHECKED

!define MUI_DIRECTORYPAGE_TEXT_TOP "Se instalará en la siguiente carpeta. Para que quede como una aplicación normal de Windows, se recomienda mantener Program Files."

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "Spanish"

; ---------------------------------------------------------------------------
; Comprobaciones previas
; ---------------------------------------------------------------------------

Function .onInit
  ; El ejecutable es de 64 bits: no se instala en Windows de 32 bits.
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "${APP_NAME} requiere Windows de 64 bits."
    Abort
  ${EndIf}

  SetRegView 64

  ; En una actualización se conserva la carpeta elegida anteriormente.
  ReadRegStr $0 HKLM "${APP_REG_KEY}" "InstallLocation"
  ${If} $0 != ""
    StrCpy $INSTDIR $0
  ${EndIf}

  ; Si la aplicación ya está abierta, Windows bloquea el .exe y la
  ; instalación fallaría a medias. Se pide cerrarla antes de continuar.
  ; find devuelve 0 si encuentra el proceso y 1 si no lo encuentra.
  nsExec::Exec 'cmd /C tasklist /FI "IMAGENAME eq ${APP_EXE}" /NH | find /I "${APP_EXE}" >NUL'
  Pop $0
  ${If} $0 == 0
    ${If} ${Silent}
      SetErrorLevel 2
      Quit
    ${EndIf}
    MessageBox MB_OK|MB_ICONEXCLAMATION "Cierra ${APP_NAME} antes de instalarlo."
    Abort
  ${EndIf}
FunctionEnd

; ---------------------------------------------------------------------------
; Instalación
; ---------------------------------------------------------------------------

Section "Aplicación" SEC_APP
  SectionIn RO

  SetOutPath "$INSTDIR"
  File /r /x "uninstall.exe" /x "LEEME.txt" /x "portable.txt" /x "datos" "${SOURCE_DIR}/*.*"
  File /oname=LEEME.txt "LEEME-instalado.txt"

  ; El paquete de instalación nunca debe quedar en modo portable. Si por
  ; error se copió una carpeta datos, se elimina: los datos van a AppData.
  RMDir /r "$INSTDIR\datos"

  WriteUninstaller "$INSTDIR\uninstall.exe"

  ; Accesos directos para todos los usuarios (la instalación es por máquina).
  SetShellVarContext all
  CreateDirectory "$SMPROGRAMS\${APP_MENU_FOLDER}"
  CreateShortCut "$SMPROGRAMS\${APP_MENU_FOLDER}\${APP_SHORTCUT}.lnk" \
                 "$INSTDIR\${APP_EXE}" "" "$INSTDIR\${APP_EXE}" 0
  SetShellVarContext current

  ; Entrada en «Aplicaciones y características» / «Programas y características».
  WriteRegStr HKLM "${APP_REG_KEY}" "DisplayName"     "${APP_NAME}"
  WriteRegStr HKLM "${APP_REG_KEY}" "DisplayVersion"  "${APP_VERSION}"
  WriteRegStr HKLM "${APP_REG_KEY}" "Publisher"       "${APP_PUBLISHER}"
  WriteRegStr HKLM "${APP_REG_KEY}" "Contact"         "${APP_CONTACT}"
  WriteRegStr HKLM "${APP_REG_KEY}" "DisplayIcon"     "$INSTDIR\${APP_EXE}"
  WriteRegStr HKLM "${APP_REG_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${APP_REG_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKLM "${APP_REG_KEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKLM "${APP_REG_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${APP_REG_KEY}" "NoRepair" 1

  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKLM "${APP_REG_KEY}" "EstimatedSize" "$0"
SectionEnd

Section "Icono en el escritorio" SEC_DESKTOP
  SetShellVarContext all
  CreateShortCut "$DESKTOP\${APP_SHORTCUT}.lnk" \
                 "$INSTDIR\${APP_EXE}" "" "$INSTDIR\${APP_EXE}" 0
  SetShellVarContext current
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_APP} "Programa, bibliotecas de Qt y recursos necesarios para ejecutar ${APP_NAME}."
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_DESKTOP} "Crea un acceso directo a ${APP_NAME} en el escritorio."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; ---------------------------------------------------------------------------
; Desinstalación
; ---------------------------------------------------------------------------

Function un.onInit
  SetRegView 64

  ; Si la aplicación sigue abierta, la carpeta de instalación no se puede
  ; borrar del todo. Se avisa antes de empezar.
  nsExec::Exec 'cmd /C tasklist /FI "IMAGENAME eq ${APP_EXE}" /NH | find /I "${APP_EXE}" >NUL'
  Pop $0
  ${If} $0 == 0
    ${If} ${Silent}
      SetErrorLevel 2
      Quit
    ${EndIf}
    MessageBox MB_OK|MB_ICONEXCLAMATION "Cierra ${APP_NAME} antes de desinstalarlo."
    Abort
  ${EndIf}
FunctionEnd

Section "Uninstall"
  ; Los accesos directos se crearon para todos los usuarios.
  SetShellVarContext all
  Delete "$DESKTOP\${APP_SHORTCUT}.lnk"
  Delete "$SMPROGRAMS\${APP_MENU_FOLDER}\${APP_SHORTCUT}.lnk"

  ; Solo se borra la carpeta del menú si ha quedado vacía.
  RMDir "$SMPROGRAMS\${APP_MENU_FOLDER}"

  ; A partir de aquí se usan las carpetas del usuario actual.
  SetShellVarContext current

  DeleteRegKey HKLM "${APP_REG_KEY}"

  ; En modo silencioso (por ejemplo, desde la Store) se conservan los datos.
  IfSilent conservarDatos
  MessageBox MB_YESNO|MB_ICONQUESTION \
    "¿Quieres borrar también los marcadores, la agenda, la configuración y la caché?$\r$\n$\r$\nSí: desinstalación completa.$\r$\nNo: se conservan los datos para una futura instalación." \
    IDNO conservarDatos
    Call un.BorrarDatosUsuario
  conservarDatos:

  ; Se elimina la carpeta del programa. El desinstalador de NSIS se ejecuta
  ; desde una copia temporal, así que puede borrar su propia carpeta.
  RMDir /r "$INSTDIR"
SectionEnd

Function un.BorrarDatosUsuario
  ; Datos de la versión actual.
  RMDir /r "$APPDATA\Gestor de archivos"
  RMDir /r "$LOCALAPPDATA\Gestor de archivos"

  ; Restos de versiones anteriores, que usaban el nombre del desarrollador.
  RMDir /r "$APPDATA\Juan Miguel Martin\Gestor de archivos"
  RMDir /r "$LOCALAPPDATA\Juan Miguel Martin\Gestor de archivos"
  RMDir "$APPDATA\Juan Miguel Martin"
  RMDir "$LOCALAPPDATA\Juan Miguel Martin"

  ; Configuración antigua en el registro. La versión actual ya no escribe ahí,
  ; pero se limpia si quedó de versiones anteriores.
  DeleteRegKey HKCU "Software\Juan Miguel Martin\Gestor de archivos"
  DeleteRegKey HKCU "Software\Juan Miguel Martin"
FunctionEnd
