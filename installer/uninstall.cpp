// Desinstalador mínimo para Gestor de archivos (Windows).
// No usa Qt: se compila estático para poder ejecutarse aunque falten las DLL.

#define _WIN32_WINNT 0x0601
#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif

#include <windows.h>
#include <shellapi.h>
#include <shlobj.h>
#include <tlhelp32.h>

#include <string>
#include <vector>

namespace {

constexpr wchar_t kAppExe[] = L"appGestor_de_archivos.exe";
constexpr wchar_t kOrgName[] = L"Juan Miguel Martin";
constexpr wchar_t kAppName[] = L"Gestor de archivos";

std::wstring moduleDirectory()
{
    std::vector<wchar_t> buffer(MAX_PATH);
    for (;;) {
        const DWORD length = GetModuleFileNameW(nullptr, buffer.data(),
                                                static_cast<DWORD>(buffer.size()));
        if (length == 0)
            return {};
        if (length < buffer.size() - 1)
            break;
        buffer.resize(buffer.size() * 2);
    }

    std::wstring path(buffer.data());
    const std::wstring::size_type separator = path.find_last_of(L"\\/");
    return separator == std::wstring::npos ? path : path.substr(0, separator);
}

bool isApplicationRunning()
{
    const HANDLE snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snapshot == INVALID_HANDLE_VALUE)
        return false;

    PROCESSENTRY32W entry{};
    entry.dwSize = sizeof(entry);

    bool found = false;
    if (Process32FirstW(snapshot, &entry)) {
        do {
            if (_wcsicmp(entry.szExeFile, kAppExe) == 0) {
                found = true;
                break;
            }
        } while (Process32NextW(snapshot, &entry));
    }

    CloseHandle(snapshot);
    return found;
}

std::wstring baseDirectory(int folder)
{
    wchar_t base[MAX_PATH] = {};
    if (FAILED(SHGetFolderPathW(nullptr, folder, nullptr, SHGFP_TYPE_CURRENT, base)))
        return {};

    return std::wstring(base);
}

void removeEmptyDirectory(const std::wstring &path)
{
    if (!path.empty())
        RemoveDirectoryW(path.c_str());
}

void removeTree(const std::wstring &path)
{
    if (path.empty())
        return;

    std::wstring from = path;
    from.push_back(L'\0');
    from.push_back(L'\0');

    SHFILEOPSTRUCTW operation{};
    operation.wFunc = FO_DELETE;
    operation.pFrom = from.c_str();
    operation.fFlags = FOF_SILENT | FOF_NOCONFIRMATION | FOF_NOERRORUI;
    SHFileOperationW(&operation);
}

void removeUserData()
{
    const std::wstring roaming = baseDirectory(CSIDL_APPDATA);
    const std::wstring local = baseDirectory(CSIDL_LOCAL_APPDATA);

    if (!roaming.empty()) {
        removeTree(roaming + L"\\" + kAppName);
        removeTree(roaming + L"\\" + kOrgName + L"\\" + kAppName);
        removeEmptyDirectory(roaming + L"\\" + kOrgName);
    }

    if (!local.empty()) {
        removeTree(local + L"\\" + kAppName);
        removeTree(local + L"\\" + kOrgName + L"\\" + kAppName);
        removeEmptyDirectory(local + L"\\" + kOrgName);
    }

    RegDeleteTreeW(HKEY_CURRENT_USER,
                   L"Software\\Juan Miguel Martin\\Gestor de archivos");
    // Solo se borra si ha quedado vacía.
    RegDeleteKeyW(HKEY_CURRENT_USER, L"Software\\Juan Miguel Martin");
}

bool isPortableCopy(const std::wstring &directory)
{
    const std::wstring marker = directory + L"\\portable.txt";
    if (GetFileAttributesW(marker.c_str()) != INVALID_FILE_ATTRIBUTES)
        return true;

    const std::wstring dataFolder = directory + L"\\datos";
    const DWORD attributes = GetFileAttributesW(dataFolder.c_str());
    return attributes != INVALID_FILE_ATTRIBUTES
        && (attributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
}

bool prepareRemovalScript(const std::wstring &directory, std::wstring &scriptPath)
{
    wchar_t tempPath[MAX_PATH] = {};
    if (GetTempPathW(MAX_PATH, tempPath) == 0)
        return false;

    scriptPath = std::wstring(tempPath) + L"gestor_de_archivos_desinstalar.bat";

    std::wstring script;
    script += L"@echo off\r\n";
    script += L"cd /d \"%TEMP%\"\r\n";
    script += L"timeout /t 3 /nobreak >nul\r\n";
    script += L"rmdir /s /q \"" + directory + L"\"\r\n";
    script += L"del /f /q \"%~f0\" >nul 2>&1\r\n";

    // cmd.exe lee los .bat con la página de códigos OEM del sistema.
    const int length = WideCharToMultiByte(CP_OEMCP, 0, script.c_str(), -1,
                                            nullptr, 0, nullptr, nullptr);
    if (length <= 0)
        return false;

    std::vector<char> bytes(static_cast<size_t>(length));
    WideCharToMultiByte(CP_OEMCP, 0, script.c_str(), -1, bytes.data(), length,
                        nullptr, nullptr);

    const HANDLE file = CreateFileW(scriptPath.c_str(), GENERIC_WRITE, 0, nullptr,
                                    CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file == INVALID_HANDLE_VALUE)
        return false;

    DWORD written = 0;
    const BOOL ok = WriteFile(file, bytes.data(),
                              static_cast<DWORD>(bytes.size() - 1), &written,
                              nullptr);
    CloseHandle(file);

    return ok != FALSE;
}

bool launchRemovalScript(const std::wstring &scriptPath)
{
    std::wstring command = L"cmd.exe /d /c \"" + scriptPath + L"\"";
    STARTUPINFOW startup{};
    startup.cb = sizeof(startup);
    startup.dwFlags = STARTF_USESHOWWINDOW;
    startup.wShowWindow = SW_HIDE;

    PROCESS_INFORMATION process{};
    const BOOL started = CreateProcessW(
        nullptr, command.data(), nullptr, nullptr, FALSE,
        CREATE_NO_WINDOW, nullptr, nullptr, &startup, &process);
    if (!started)
        return false;

    CloseHandle(process.hThread);
    CloseHandle(process.hProcess);
    return true;
}

} // namespace

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int)
{
    HWND owner = nullptr;

    if (isApplicationRunning()) {
        MessageBoxW(owner,
                    L"Cierra Gestor de archivos antes de desinstalarlo.",
                    L"Desinstalar Gestor de archivos",
                    MB_OK | MB_ICONWARNING);
        return 1;
    }

    const std::wstring directory = moduleDirectory();
    if (directory.empty()) {
        MessageBoxW(owner,
                    L"No se pudo determinar la carpeta del programa.",
                    L"Desinstalar Gestor de archivos",
                    MB_OK | MB_ICONERROR);
        return 1;
    }

    const bool portable = isPortableCopy(directory);
    bool deleteData = false;

    if (portable) {
        const int confirm = MessageBoxW(
            owner,
            L"Esta copia está en modo portable.\n\n"
            L"Se eliminarán el programa y la carpeta datos con los "
            L"marcadores, la agenda, config.ini y la caché.\n\n"
            L"¿Quieres desinstalarla?",
            L"Desinstalar Gestor de archivos",
            MB_YESNO | MB_ICONWARNING | MB_DEFBUTTON2);
        if (confirm != IDYES)
            return 0;
    } else {
        const int confirm = MessageBoxW(
            owner,
            L"¿Quieres desinstalar Gestor de archivos?\n\n"
            L"Se eliminará la carpeta del programa.",
            L"Desinstalar Gestor de archivos",
            MB_YESNO | MB_ICONQUESTION | MB_DEFBUTTON2);
        if (confirm != IDYES)
            return 0;

        const int dataChoice = MessageBoxW(
            owner,
            L"¿Quieres borrar también los marcadores, la agenda, config.ini y la caché?\n\n"
            L"Sí: desinstalación completa.\n"
            L"No: se conservan los datos para una futura instalación.",
            L"Desinstalar Gestor de archivos",
            MB_YESNO | MB_ICONWARNING | MB_DEFBUTTON2);
        deleteData = (dataChoice == IDYES);
    }

    std::wstring scriptPath;
    if (!prepareRemovalScript(directory, scriptPath)) {
        MessageBoxW(owner,
                    L"No se pudo preparar la eliminación automática de la carpeta.\n\n"
                    L"Borra manualmente la carpeta de Gestor de archivos.",
                    L"Desinstalar Gestor de archivos",
                    MB_OK | MB_ICONERROR);
        return 1;
    }

    if (!portable && deleteData)
        removeUserData();

    if (!launchRemovalScript(scriptPath)) {
        MessageBoxW(owner,
                    L"No se pudo iniciar la eliminación automática de la carpeta.\n\n"
                    L"Borra manualmente la carpeta de Gestor de archivos.",
                    L"Desinstalar Gestor de archivos",
                    MB_OK | MB_ICONERROR);
        return 1;
    }

    return 0;
}
