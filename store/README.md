# Publicar Gestor de Archivos en la Microsoft Store

La Microsoft Store acepta dos tipos de paquete para aplicaciones de
escritorio. Conviene elegir uno antes de preparar la ficha:

| | MSI/EXE (setup.exe) | MSIX |
|---|---|---|
| Instalación | `C:\Program Files\Gestor de Archivos` | `C:\Program Files\WindowsApps` |
| Icono en el escritorio | Sí, lo crea el instalador | No de forma nativa |
| Menú Inicio | Sí, en `Oficina` | Sí, en `Oficina` mediante `VisualGroup` |
| Firma | Certificado de confianza (no autofirmado) | Microsoft firma el paquete |
| Actualizaciones | Manuales | Automáticas |
| Datos en `%APPDATA%` | Acceso directo | Puede virtualizarse por paquete |
| Coste de firma | Certificado OV (precio según proveedor) o Azure Trusted Signing | Gratis |

Si el icono del escritorio y el acceso directo a los datos existentes en
`%APPDATA%\Gestor de archivos` son fijos, la vía natural es **MSI/EXE**. MSIX
también agrupa la entrada del menú Inicio en `Oficina` (atributo `VisualGroup`)
y se actualiza solo, pero no crea un icono en el escritorio de forma nativa y
puede virtualizar las escrituras en `%APPDATA%`. Si prefieres no comprar
certificado y aceptas esas limitaciones, usa **MSIX**.

## Antes de empezar

1. Crea una cuenta de desarrollador en <https://storedeveloper.microsoft.com>.
2. Reserva el nombre de la aplicación en Partner Center.
3. Anota los datos de **Identidad** de la aplicación:
   - `Identity Name` (por ejemplo, `12345JuanMiguelMartin.GestordeArchivos`);
   - `Publisher` (por ejemplo, `CN=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`);
   - `Publisher display name`.
4. Prepara una **URL pública de política de privacidad**. La Store la exige
   para aplicaciones Win32/MSIX de escritorio, aunque no se recojan datos.
5. Prepara capturas de pantalla, descripción, categoría, clasificación de
   edad y datos de contacto.

No subas la carpeta portable ni el ZIP de `dist/`. Hay que subir el
instalador o el MSIX.

---

## Opción A: instalador MSI/EXE

### Generar el instalador

Ya existe una versión generada:

```text
dist/Gestor_de_archivos-1.0.0-win64-setup.exe
```

Para reconstruirlo en Windows 11:

```powershell
winget install -e --id NSIS.NSIS
powershell -ExecutionPolicy Bypass -File packaging\build_windows_installer.ps1
```

El instalador instala en Program Files, crea el icono del escritorio y el
acceso **Inicio → Oficina → Gestor de Archivos**. También admite `/S`, que es
el modo silencioso que usa la Store.

### Firmar el instalador y los ejecutables

La Store exige que el instalador y todos los `.exe` y `.dll` que contiene
estén firmados con un certificado que encadene con una autoridad del programa
[Microsoft Trusted Root](https://learn.microsoft.com/security/trusted-root/participants-list).
Un certificado autofirmado no sirve para esta vía.

El script puede firmar el contenido y el instalador:

```powershell
powershell -ExecutionPolicy Bypass -File packaging\build_windows_installer.ps1 `
  -SignPfx C:\ruta\certificado.pfx `
  -SignPassword "contraseña"
```

El script firma primero los `.exe`/`.dll` de
`dist/Gestor_de_archivos-<versión>-win64`, luego genera el setup y lo firma
también. Si tu certificado está en un token o HSM, firma con la herramienta
del proveedor y usa `-SkipPayloadSigning` si ya firmaste el contenido.

Para conseguir el certificado hay dos opciones habituales:

- **Azure Trusted Signing**: suscripción mensual, sin token físico; Microsoft
  valida la identidad del desarrollador.
- **Certificado OV/EV** de una CA (DigiCert, Sectigo, GlobalSign, etc.):
  suele entregarse en un token USB o HSM y tiene coste anual.

Un certificado autofirmado solo sirve para probar el instalador en tu equipo;
no vale para la Store.

### Alojar el instalador en una URL HTTPS

En la vía MSI/EXE, Partner Center **no recibe el archivo**: hay que darle una
URL HTTPS directa y versionada. La URL no puede cambiar para esa versión y el
instalador no puede ser un descargador que baje archivos durante la
instalación. El `setup.exe` de NSIS ya es offline.

Opciones gratuitas o sencillas:

- **GitHub Releases**: crea un release con etiqueta `v1.0.0`, adjunta el
  `setup.exe` y usa la URL del asset:
  `https://github.com/<usuario>/<repo>/releases/download/v1.0.0/Gestor_de_archivos-1.0.0-win64-setup.exe`.
- **Azure Blob Storage** u otro almacenamiento estático con HTTPS.
- **Servidor propio**, siempre que la URL sea directa y estable.

Comprueba que la URL descarga el `.exe` sin pasar por una página intermedia
de inicio de sesión o de publicidad.

### Enviar a Partner Center

En **Nuevo producto → Aplicación → MSI o EXE**:

- **Arquitectura**: x64.
- **URL del instalador**: la URL HTTPS anterior.
- **Parámetros de instalación**: `/S`.
- **Instalación silenciosa**: sí.
- **Idioma**: español (España) y, si quieres, inglés.

La Store no actualiza automáticamente las aplicaciones MSI/EXE. Cada nueva
versión hay que firmarla, alojarla en una URL nueva y subirla a Partner
Center; el usuario tendrá que actualizarla.

---

## Opción B: paquete MSIX

MSIX no necesita certificado de pago para la Store: Microsoft vuelve a firmar
el paquete durante la certificación. Windows instala la aplicación en
`C:\Program Files\WindowsApps` y el menú Inicio aparece automáticamente dentro
de la carpeta **Oficina**, porque el manifiesto declara `VisualGroup="Oficina"`.

MSIX no crea un icono en el escritorio de forma nativa. `desktop7:Shortcut`
puede hacerlo, pero exige incluir un archivo `.lnk` real dentro del paquete y
probar el resultado en Windows 11; por eso el proyecto no depende de esa
extensión y remite a MSI/EXE cuando el icono del escritorio es obligatorio.

La otra contrapartida es que MSIX puede redirigir las escrituras de `%APPDATA%`
a una carpeta privada del paquete. Si la aplicación debe seguir usando tal cual
los datos que ya existen en `%APPDATA%\Gestor de archivos`, usa la vía
MSI/EXE. Para MSIX habría que probar la migración en un equipo limpio y, si
hace falta, copiar los datos a la carpeta virtualizada o añadir una
migración en la aplicación.

### Requisitos

- Windows 11 con el **Windows SDK** instalado (aporta `MakeAppx.exe`):
  <https://developer.microsoft.com/windows/downloads/windows-sdk/>
- Los datos de identidad de Partner Center.

### Generar el MSIX

```powershell
powershell -ExecutionPolicy Bypass -File packaging\build_msix.ps1 `
  -Publisher "CN=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" `
  -IdentityName "12345JuanMiguelMartin.GestordeArchivos"
```

El resultado queda en:

```text
dist/Gestor_de_archivos-1.0.0-x64.msix
```

El script copia la carpeta desplegada, añade los iconos de `store/Assets`,
genera `AppxManifest.xml` a partir de `store/AppxManifest.xml.in` y empaqueta
con `MakeAppx`. La versión de CMake (`1.0.0`) se convierte automáticamente a
cuatro componentes (`1.0.0.0`), como exige MSIX.

### Probar el MSIX en tu equipo

Para instalar un MSIX sin publicar hace falta que el certificado esté en el
almacén de confianza del equipo. Puedes crear un certificado de prueba y
firmar el paquete:

```powershell
# Certificado de prueba (solo para pruebas locales)
$cert = New-SelfSignedCertificate `
  -Type Custom `
  -Subject "CN=Gestor de Archivos Pruebas" `
  -KeyUsage DigitalSignature `
  -FriendlyName "Gestor de Archivos Pruebas" `
  -CertStoreLocation "Cert:\CurrentUser\My" `
  -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}")

Export-PfxCertificate -Cert $cert `
  -FilePath build\msix\prueba.pfx `
  -Password (ConvertTo-SecureString "Prueba123" -Force -AsPlainText)

# El Publisher del manifiesto debe coincidir con el Subject del certificado.
powershell -ExecutionPolicy Bypass -File packaging\build_msix.ps1 `
  -Publisher "CN=Gestor de Archivos Pruebas" `
  -IdentityName "JuanMiguelMartin.GestordeArchivos" `
  -SignPfx build\msix\prueba.pfx `
  -SignPassword "Prueba123"

# Confiar en el certificado (ejecutar como administrador)
Import-Certificate -CertStoreLocation "Cert:\LocalMachine\TrustedPeople" `
  -FilePath (Get-ChildItem Cert:\CurrentUser\My |
      Where-Object { $_.Subject -eq "CN=Gestor de Archivos Pruebas" } |
      Select-Object -First 1).PSPath
```

Para subir a la Store no hace falta este certificado: el paquete MSIX sin
firmar se puede enviar y Microsoft lo firma al certificarlo.

### Enviar a Partner Center

En **Nuevo producto → Aplicación → MSIX o AppX**:

- Sube el `.msix`.
- Revisa que `Identity Name`, `Publisher` y versión coincidan con la ficha.
- Completa la ficha, la clasificación de edad y la política de privacidad.

---

## Lista de comprobación antes de enviar

- [ ] El nombre de la aplicación está reservado en Partner Center.
- [ ] `Identity Name` y `Publisher` del manifiesto coinciden exactamente con
      los de Partner Center.
- [ ] La versión del paquete es superior a la anterior y tiene cuatro
      componentes en MSIX.
- [ ] El instalador MSI/EXE está firmado, si usas esa vía.
- [ ] Hay una URL HTTPS directa y versionada del instalador MSI/EXE.
- [ ] El instalador funciona en modo silencioso con `/S`.
- [ ] La aplicación arranca desde una instalación limpia en Windows 11.
- [ ] En MSI/EXE, la aplicación guarda los datos en `%APPDATA%` y no escribe
      en `C:\Program Files`.
- [ ] En MSIX, se ha comprobado dónde quedan los datos y si se conservan al
      actualizar o desinstalar.
- [ ] La política de privacidad tiene una URL pública.
- [ ] Hay capturas de pantalla actualizadas.
- [ ] Se ha probado con el **Windows App Certification Kit**.
- [ ] No se ha incluido la carpeta `datos/`, `portable.txt` ni el ZIP
      portable en el paquete.

## Notas sobre los datos

La aplicación no usa el registro de Windows para su configuración. Tanto en
la carpeta portable como en una instalación normal escribe en:

```text
%APPDATA%\Gestor de archivos\        marcadores, agenda y config.ini
%LOCALAPPDATA%\Gestor de archivos\   caché de Qt
```

En la instalación MSI/EXE esas rutas son las reales del perfil del usuario.
El desinstalador pregunta si se quieren borrar esos datos; en modo silencioso
los conserva.

En MSIX las escrituras pueden redirigirse a
`%LOCALAPPDATA%\Packages\<PackageFamilyName>\LocalCache\...`. La aplicación
seguirá funcionando, pero los datos no estarán en la misma carpeta que antes
y una instalación MSI/EXE posterior no los verá automáticamente. Si eso es
importante, usa MSI/EXE.

El desinstalador de NSIS no forma parte del paquete MSIX: de la desinstalación
se encarga Windows y no borra los datos del usuario.
