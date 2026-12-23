#include "apppaths.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSettings>
#include <QStandardPaths>
#include <QStringList>

namespace {

constexpr char kPortableMarker[] = "portable.txt";
constexpr char kLegacyOrganizationName[] = "Juan Miguel Martin";

bool directoryIsWritable(const QString &path)
{
    if (path.isEmpty())
        return false;

    if (!QDir().mkpath(path))
        return false;

    QFile probe(QDir(path).filePath(QStringLiteral(".escritura")));
    if (!probe.open(QIODevice::WriteOnly))
        return false;

    probe.close();
    probe.remove();
    return true;
}

void copyFileIfMissing(const QString &source, const QString &target)
{
    if (source.isEmpty() || target.isEmpty() || source == target)
        return;
    if (!QFileInfo::exists(source) || QFileInfo::exists(target))
        return;

    QDir().mkpath(QFileInfo(target).absolutePath());
    QFile::copy(source, target);
}

QString configFileIn(const QString &directory)
{
    return directory.isEmpty() ? QString()
                               : directory + QStringLiteral("/config.ini");
}

/* Carpeta usada por las versiones anteriores, que incluían el nombre del
 * desarrollador como organización: <base>/Juan Miguel Martin/<aplicación>. */
QString legacyDataDirectory()
{
    const QString current = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (current.isEmpty())
        return {};

    const QString base = QFileInfo(current).absolutePath();
    if (base.isEmpty())
        return {};

    return base + QLatin1Char('/') + QLatin1String(kLegacyOrganizationName)
        + QLatin1Char('/') + QCoreApplication::applicationName();
}

} // namespace

namespace AppPaths {

QString applicationDirectory()
{
    // Dentro de un AppImage el ejecutable vive en una imagen de solo lectura.
    // Para el modo portable se usa la carpeta donde está el propio .AppImage.
    const QString appImage = qEnvironmentVariable("APPIMAGE");
    if (!appImage.isEmpty()) {
        const QFileInfo info(appImage);
        if (info.exists())
            return info.absolutePath();
    }

    return QCoreApplication::applicationDirPath();
}

QString standardDataDirectory()
{
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
}

QString portableDataDirectory()
{
    return applicationDirectory() + QStringLiteral("/datos");
}

bool isPortableRequested()
{
    const QStringList arguments = QCoreApplication::arguments();
    if (arguments.contains(QStringLiteral("--portable"))
        || arguments.contains(QStringLiteral("-p"))) {
        return true;
    }

    return QFileInfo::exists(applicationDirectory() + QLatin1Char('/')
                             + QLatin1String(kPortableMarker));
}

bool isPortableActive()
{
    return isPortableRequested()
        && dataDirectory() == portableDataDirectory();
}

QString dataDirectory()
{
    if (isPortableRequested()) {
        const QString portable = portableDataDirectory();
        if (directoryIsWritable(portable))
            return portable;
        qWarning("La carpeta portable no se puede escribir; se usará la carpeta de usuario.");
    }

    const QString standard = standardDataDirectory();
    QDir().mkpath(standard);
    return standard;
}

QString configFile()
{
    return configFileIn(dataDirectory());
}

QString bookmarksFile()
{
    return dataDirectory() + QStringLiteral("/gestor_datos.json");
}

QString agendaFile()
{
    return dataDirectory() + QStringLiteral("/agenda_datos.json");
}

void initialize()
{
    const QString currentDirectory = dataDirectory();
    const QString currentConfig = configFileIn(currentDirectory);
    const bool portable = currentDirectory == portableDataDirectory();

    // En modo portable no se escribe caché de QML fuera de la carpeta del
    // programa; se desactiva para que el USB quede autocontenido.
    if (portable)
        qputenv("QML_DISABLE_DISK_CACHE", "1");

    // Al cambiar de modo (normal <-> portable) se importan una sola vez los
    // datos que existan en la otra ubicación. También se recuperan los datos
    // de la carpeta antigua que incluía el nombre del desarrollador. Si ya hay
    // config.ini en la ubicación actual, se respeta tal cual.
    if (!QFileInfo::exists(currentConfig)) {
        QStringList sources;
        if (portable)
            sources << standardDataDirectory() << legacyDataDirectory();
        else
            sources << portableDataDirectory() << legacyDataDirectory();

        for (const QString &source : sources) {
            if (source.isEmpty() || source == currentDirectory)
                continue;

            copyFileIfMissing(source + QStringLiteral("/gestor_datos.json"),
                              currentDirectory + QStringLiteral("/gestor_datos.json"));
            copyFileIfMissing(source + QStringLiteral("/agenda_datos.json"),
                              currentDirectory + QStringLiteral("/agenda_datos.json"));
            copyFileIfMissing(configFileIn(source), currentConfig);

            if (QFileInfo::exists(currentConfig))
                break;
        }
    }

    QSettings current(currentConfig, QSettings::IniFormat);
    const QString mode = portable ? QStringLiteral("portable")
                                  : QStringLiteral("normal");
    if (current.value(QStringLiteral("dataMode")).toString() != mode)
        current.setValue(QStringLiteral("dataMode"), mode);

    // Migración única desde QSettings nativos: en Windows lee el registro
    // HKEY_CURRENT_USER de versiones anteriores y lo copia al .ini. A partir
    // de aquí la aplicación ya no escribe en el registro.
    if (!current.value(QStringLiteral("legacySettingsMigrated"), false).toBool()) {
        QSettings legacy(QSettings::NativeFormat, QSettings::UserScope,
                         QString::fromLatin1(kLegacyOrganizationName),
                         QCoreApplication::applicationName());

        const QStringList keys = legacy.allKeys();
        for (const QString &key : keys) {
            if (!current.contains(key))
                current.setValue(key, legacy.value(key));
        }

        if (!current.contains(QStringLiteral("companyName"))
            && current.contains(QStringLiteral("hotelName"))) {
            current.setValue(QStringLiteral("companyName"),
                             current.value(QStringLiteral("hotelName")));
        }

        current.setValue(QStringLiteral("legacySettingsMigrated"), true);
    }

    current.sync();
}

} // namespace AppPaths
