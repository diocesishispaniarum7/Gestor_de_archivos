#include "officemodel.h"

#include "apppaths.h"

#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStringList>

OfficeModel::OfficeModel(QObject *parent)
    : QAbstractListModel(parent)
{
    loadRootFromSettings();
}

void OfficeModel::loadRootFromSettings()
{
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    const QString path = settings.value(QStringLiteral("officeRoot")).toString();
    if (path.isEmpty())
        return;

    if (!QFileInfo(path).isDir()) {
        settings.remove(QStringLiteral("officeRoot"));
        return;
    }

    setRootPath(path);
}

int OfficeModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_visibleEntries.size();
}

QVariant OfficeModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_visibleEntries.size())
        return {};

    const OfficeEntry &entry = m_visibleEntries.at(index.row());

    switch (role) {
    case NameRole:
        return entry.name;
    case RelativePathRole:
        return entry.relativePath;
    case AbsolutePathRole:
        return entry.absolutePath;
    case IsDirRole:
        return entry.isDir;
    case SizeRole:
        return entry.isDir ? QVariant() : entry.size;
    case SizeTextRole:
        return entry.isDir ? QStringLiteral("-") : formatSize(entry.size);
    case ExtensionRole:
        return entry.extension;
    case BadgeTextRole:
        return entry.badgeText;
    case BadgeColorRole:
        return entry.badgeColor;
    default:
        return {};
    }
}

QHash<int, QByteArray> OfficeModel::roleNames() const
{
    return {
        {NameRole, "name"},
        {RelativePathRole, "relativePath"},
        {AbsolutePathRole, "absolutePath"},
        {IsDirRole, "isDir"},
        {SizeRole, "size"},
        {SizeTextRole, "sizeText"},
        {ExtensionRole, "extension"},
        {BadgeTextRole, "badgeText"},
        {BadgeColorRole, "badgeColor"},
    };
}

QString OfficeModel::rootName() const
{
    if (m_rootPath.isEmpty())
        return {};
    const QString name = QFileInfo(m_rootPath).fileName();
    return name.isEmpty() ? m_rootPath : name;
}

QString OfficeModel::currentName() const
{
    if (m_currentPath.isEmpty())
        return rootName();
    const QString name = QFileInfo(m_currentPath).fileName();
    return name.isEmpty() ? rootName() : name;
}

QVariantList OfficeModel::breadcrumb() const
{
    QVariantList items;
    items.append(QVariantMap{
        {QStringLiteral("name"), tr("Inicio")},
        {QStringLiteral("path"), QString()},
    });

    if (m_relativePath.isEmpty())
        return items;

    QString accumulated;
    const QStringList parts = m_relativePath.split(QLatin1Char('/'), Qt::SkipEmptyParts);
    for (const QString &part : parts) {
        if (!accumulated.isEmpty())
            accumulated += QLatin1Char('/');
        accumulated += part;
        items.append(QVariantMap{
            {QStringLiteral("name"), part},
            {QStringLiteral("path"), accumulated},
        });
    }

    return items;
}

void OfficeModel::setFilter(const QString &filter)
{
    if (filter == m_filter)
        return;
    m_filter = filter;
    rebuildVisibleEntries();
    emit filterChanged();
}

bool OfficeModel::setRootFolder(const QUrl &folderUrl)
{
    const QString path = folderUrl.isLocalFile() ? folderUrl.toLocalFile()
                                                 : folderUrl.toString();
    return setRootPath(path);
}

bool OfficeModel::setRootPath(const QString &path)
{
    const QFileInfo folderInfo(path);
    if (!folderInfo.exists() || !folderInfo.isDir()) {
        emit error(tr("La carpeta seleccionada no existe o no es un directorio."));
        return false;
    }

    const QString canonical = folderInfo.canonicalFilePath();
    if (canonical.isEmpty()) {
        emit error(tr("No se pudo acceder a la carpeta seleccionada."));
        return false;
    }

    const bool changed = canonical != m_rootPath;
    m_rootPath = canonical;

    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.setValue(QStringLiteral("officeRoot"), m_rootPath);

    if (changed)
        emit rootPathChanged();

    m_currentPath.clear();
    m_relativePath.clear();
    navigateTo(QString());

    if (changed)
        emit info(tr("Carpeta raíz de Oficina configurada: %1")
                      .arg(QDir::toNativeSeparators(m_rootPath)));
    return true;
}

void OfficeModel::refresh()
{
    if (m_currentPath.isEmpty())
        return;
    rebuildEntries();
}

void OfficeModel::goHome()
{
    navigateTo(QString());
}

void OfficeModel::goUp()
{
    if (m_relativePath.isEmpty())
        return;

    const QString parent = QFileInfo(m_currentPath).absolutePath();
    const QString relative = QDir(m_rootPath).relativeFilePath(parent);
    navigateTo(relative == QStringLiteral(".") ? QString() : relative);
}

void OfficeModel::navigateTo(const QString &relativePath)
{
    if (m_rootPath.isEmpty()) {
        emit error(tr("Selecciona primero la carpeta raíz de Oficina."));
        return;
    }

    QString absolute;
    if (!resolveInsideRoot(relativePath, &absolute)) {
        emit error(tr("No se pudo abrir esa carpeta."));
        return;
    }

    if (!QFileInfo(absolute).isDir()) {
        emit error(tr("La ruta seleccionada no es una carpeta."));
        return;
    }

    m_currentPath = absolute;
    m_relativePath = QDir(m_rootPath).relativeFilePath(absolute);
    if (m_relativePath == QStringLiteral("."))
        m_relativePath.clear();
    m_relativePath.replace(QLatin1Char('\\'), QLatin1Char('/'));

    rebuildEntries();
    emit currentPathChanged();
}

void OfficeModel::openIndex(int row)
{
    const OfficeEntry entry = entryAt(row);
    if (entry.name.isEmpty())
        return;

    if (entry.isDir) {
        navigateTo(entry.relativePath);
        return;
    }

    if (!QDesktopServices::openUrl(QUrl::fromLocalFile(entry.absolutePath)))
        emit error(tr("No se pudo abrir «%1».").arg(entry.name));
}

void OfficeModel::revealIndex(int row)
{
    const OfficeEntry entry = entryAt(row);
    if (entry.name.isEmpty())
        return;

#ifdef Q_OS_WIN
    const bool ok = QProcess::startDetached(
        QStringLiteral("explorer.exe"),
        {QStringLiteral("/select,"), QDir::toNativeSeparators(entry.absolutePath)});
#elif defined(Q_OS_MACOS)
    const bool ok = QProcess::startDetached(
        QStringLiteral("open"), {QStringLiteral("-R"), entry.absolutePath});
#else
    const bool ok = QDesktopServices::openUrl(
        QUrl::fromLocalFile(QFileInfo(entry.absolutePath).absolutePath()));
#endif

    if (!ok)
        emit error(tr("No se pudo mostrar la ubicación de «%1».").arg(entry.name));
}

void OfficeModel::saveCopyIndex(int row, const QUrl &targetUrl)
{
    const OfficeEntry entry = entryAt(row);
    if (entry.name.isEmpty())
        return;
    if (entry.isDir) {
        emit error(tr("Selecciona un archivo, no una carpeta."));
        return;
    }

    QString target = targetUrl.toLocalFile();
    if (target.isEmpty()) {
        emit error(tr("No se seleccionó ninguna ubicación de destino."));
        return;
    }

    if (QFileInfo(target).isDir())
        target = QDir(target).filePath(entry.name);

    if (QFileInfo(target).absoluteFilePath() == QFileInfo(entry.absolutePath).absoluteFilePath()) {
        emit info(tr("El archivo ya está en esa ubicación."));
        return;
    }

    if (QFile::exists(target) && !QFile::remove(target)) {
        emit error(tr("No se pudo reemplazar el archivo de destino."));
        return;
    }

    if (!QFile::copy(entry.absolutePath, target)) {
        emit error(tr("No se pudo guardar la copia del archivo."));
        return;
    }

    emit info(tr("Copia guardada en %1").arg(QDir::toNativeSeparators(target)));
}

QString OfficeModel::parentFolderPath() const
{
    return m_currentPath.isEmpty() ? m_rootPath : QFileInfo(m_currentPath).absolutePath();
}

QUrl OfficeModel::rootFolderUrl() const
{
    // Sin carpeta configurada, el selector se abre en la carpeta de inicio.
    const QString path = m_rootPath.isEmpty() ? QDir::homePath() : m_rootPath;
    return QUrl::fromLocalFile(path);
}

void OfficeModel::clearRoot()
{
    m_rootPath.clear();
    m_currentPath.clear();
    m_relativePath.clear();
    m_filter.clear();
    m_allEntries.clear();

    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.remove(QStringLiteral("officeRoot"));

    rebuildVisibleEntries();
    emit rootPathChanged();
    emit currentPathChanged();
    emit filterChanged();
}

void OfficeModel::rebuildEntries()
{
    m_allEntries.clear();

    if (m_currentPath.isEmpty()) {
        rebuildVisibleEntries();
        return;
    }

    QDir directory(m_currentPath);
    const QFileInfoList infos = directory.entryInfoList(
        QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Readable,
        QDir::DirsFirst | QDir::Name | QDir::IgnoreCase);

    for (const QFileInfo &info : infos) {
        const QString name = info.fileName();
        if (name.startsWith(QLatin1Char('.')) || name == QStringLiteral("__pycache__"))
            continue;

        OfficeEntry entry;
        entry.name = name;
        entry.absolutePath = info.absoluteFilePath();
        entry.relativePath = QDir(m_rootPath)
                                 .relativeFilePath(entry.absolutePath)
                                 .replace(QLatin1Char('\\'), QLatin1Char('/'));
        entry.isDir = info.isDir();
        entry.size = entry.isDir ? 0 : info.size();

        if (entry.isDir) {
            entry.badgeText = QStringLiteral("DIR");
            entry.badgeColor = QStringLiteral("#d97706");
        } else {
            entry.extension = info.suffix().toLower();
            entry.badgeText = badgeForExtension(entry.extension, &entry.badgeColor);
        }

        m_allEntries.append(entry);
    }

    rebuildVisibleEntries();
}

void OfficeModel::rebuildVisibleEntries()
{
    beginResetModel();
    if (m_filter.trimmed().isEmpty()) {
        m_visibleEntries = m_allEntries;
    } else {
        const QString needle = m_filter.trimmed();
        m_visibleEntries.clear();
        for (const OfficeEntry &entry : m_allEntries) {
            if (entry.name.contains(needle, Qt::CaseInsensitive))
                m_visibleEntries.append(entry);
        }
    }
    endResetModel();
    emit countChanged();
}

bool OfficeModel::resolveInsideRoot(const QString &relative, QString *absolute) const
{
    QString clean = relative.trimmed();
    clean.replace(QLatin1Char('\\'), QLatin1Char('/'));
    if (clean.isEmpty() || clean == QStringLiteral(".")) {
        clean.clear();
    } else {
        while (clean.startsWith(QLatin1Char('/')))
            clean.remove(0, 1);
        const QString normalized = QDir::cleanPath(clean);
        if (normalized == QStringLiteral("..") || normalized.startsWith(QStringLiteral("../")))
            return false;
        clean = normalized;
    }

    const QFileInfo rootInfo(m_rootPath);
    const QString rootCanonical = rootInfo.canonicalFilePath();
    if (rootCanonical.isEmpty())
        return false;

    const QString candidate = clean.isEmpty()
        ? m_rootPath
        : QDir(m_rootPath).absoluteFilePath(clean);
    const QFileInfo candidateInfo(candidate);
    if (!candidateInfo.exists())
        return false;

    const QString canonical = candidateInfo.canonicalFilePath();
    if (canonical.isEmpty())
        return false;

    const QString inside = QDir(rootCanonical).relativeFilePath(canonical);
    if (inside == QStringLiteral("..") || inside.startsWith(QStringLiteral("../"))
        || QDir::isAbsolutePath(inside)) {
        return false;
    }

    *absolute = canonical;
    return true;
}

OfficeEntry OfficeModel::entryAt(int row) const
{
    if (row < 0 || row >= m_visibleEntries.size())
        return {};
    return m_visibleEntries.at(row);
}

QString OfficeModel::formatSize(qint64 bytes)
{
    if (bytes <= 0)
        return QStringLiteral("0 B");

    static const QStringList units = {
        QStringLiteral("B"), QStringLiteral("KB"), QStringLiteral("MB"),
        QStringLiteral("GB"), QStringLiteral("TB")
    };

    double value = static_cast<double>(bytes);
    int unit = 0;
    while (value >= 1024.0 && unit < units.size() - 1) {
        value /= 1024.0;
        ++unit;
    }

    if (unit == 0)
        return QStringLiteral("%1 B").arg(bytes);
    return QStringLiteral("%1 %2").arg(value, 0, 'f', 1).arg(units.at(unit));
}

QString OfficeModel::badgeForExtension(const QString &extension, QString *color)
{
    const QString ext = extension.toLower();

    const QStringList pdf = {QStringLiteral("pdf")};
    const QStringList word = {QStringLiteral("doc"), QStringLiteral("docx"),
                              QStringLiteral("odt"), QStringLiteral("rtf")};
    const QStringList excel = {QStringLiteral("xls"), QStringLiteral("xlsx"),
                               QStringLiteral("csv"), QStringLiteral("ods")};
    const QStringList powerpoint = {QStringLiteral("ppt"), QStringLiteral("pptx"),
                                    QStringLiteral("odp")};
    const QStringList image = {QStringLiteral("jpg"), QStringLiteral("jpeg"),
                               QStringLiteral("png"), QStringLiteral("gif"),
                               QStringLiteral("bmp"), QStringLiteral("svg"),
                               QStringLiteral("webp"), QStringLiteral("tif"),
                               QStringLiteral("tiff")};
    const QStringList audio = {QStringLiteral("mp3"), QStringLiteral("wav"),
                               QStringLiteral("flac"), QStringLiteral("ogg"),
                               QStringLiteral("m4a"), QStringLiteral("aac")};
    const QStringList video = {QStringLiteral("mp4"), QStringLiteral("avi"),
                               QStringLiteral("mkv"), QStringLiteral("mov"),
                               QStringLiteral("wmv"), QStringLiteral("webm")};
    const QStringList archive = {QStringLiteral("zip"), QStringLiteral("rar"),
                                 QStringLiteral("7z"), QStringLiteral("tar"),
                                 QStringLiteral("gz"), QStringLiteral("bz2"),
                                 QStringLiteral("xz")};
    const QStringList code = {QStringLiteral("html"), QStringLiteral("htm"),
                              QStringLiteral("css"), QStringLiteral("js"),
                              QStringLiteral("json"), QStringLiteral("xml"),
                              QStringLiteral("yml"), QStringLiteral("yaml"),
                              QStringLiteral("cpp"), QStringLiteral("h"),
                              QStringLiteral("py"), QStringLiteral("sh")};

    if (pdf.contains(ext))
        *color = QStringLiteral("#dc2626");
    else if (word.contains(ext))
        *color = QStringLiteral("#2563eb");
    else if (excel.contains(ext))
        *color = QStringLiteral("#16a34a");
    else if (powerpoint.contains(ext))
        *color = QStringLiteral("#ea580c");
    else if (image.contains(ext))
        *color = QStringLiteral("#9333ea");
    else if (audio.contains(ext))
        *color = QStringLiteral("#0891b2");
    else if (video.contains(ext))
        *color = QStringLiteral("#db2777");
    else if (archive.contains(ext))
        *color = QStringLiteral("#64748b");
    else if (code.contains(ext))
        *color = QStringLiteral("#0f766e");
    else
        *color = QStringLiteral("#64748b");

    if (ext.isEmpty())
        return QStringLiteral("FILE");
    return ext.left(4).toUpper();
}
