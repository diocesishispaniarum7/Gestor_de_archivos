#include "bookmarksmanager.h"

#include "apppaths.h"
#include "jsonsupport.h"

#include <QCollator>
#include <QDate>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QRegularExpression>
#include <QSettings>
#include <QUrl>
#include <algorithm>

namespace {

QString defaultCompanyName()
{
    return QStringLiteral("Empresa ejemplo");
}

bool isValidBookmarkUrl(const QString &url)
{
    return url.startsWith(QStringLiteral("http://"), Qt::CaseInsensitive)
        || url.startsWith(QStringLiteral("https://"), Qt::CaseInsensitive)
        || url.startsWith(QStringLiteral("file:"), Qt::CaseInsensitive);
}

QString fallbackLabel(const QString &url)
{
    const QUrl parsed(url);
    QString name = parsed.fileName();
    if (name.isEmpty())
        name = url;
    return name;
}

BookmarkEntry entryFromJson(const QJsonObject &object)
{
    BookmarkEntry entry;
    const QString url = object.value(QStringLiteral("url")).toString().trimmed();
    if (!isValidBookmarkUrl(url))
        return entry;

    entry.configured = true;
    entry.url = url;
    entry.icon = BookmarkModel::normalizeIcon(
        object.value(QStringLiteral("icon")).toString());

    QString label = object.value(QStringLiteral("label")).toString().trimmed();
    if (label.isEmpty())
        label = fallbackLabel(url);
    entry.label = label;
    return entry;
}

struct ParsedBookmarks
{
    QVector<QVector<BookmarkEntry>> sheets;
    QString companyName;
    bool found = false;
};

ParsedBookmarks parseBookmarks(const QJsonObject &root)
{
    ParsedBookmarks parsed;
    parsed.sheets.resize(BookmarksManager::SheetCount);
    for (auto &sheet : parsed.sheets)
        sheet.resize(BookmarksManager::SquaresPerSheet);

    // «empresa» es la clave actual; «hotel» se conserva para leer archivos antiguos.
    parsed.companyName = root.value(QStringLiteral("empresa")).toString().trimmed();
    if (parsed.companyName.isEmpty())
        parsed.companyName = root.value(QStringLiteral("hotel")).toString().trimmed();

    auto readSheet = [](const QJsonObject &source) {
        QVector<BookmarkEntry> sheet(BookmarksManager::SquaresPerSheet);
        for (auto it = source.constBegin(); it != source.constEnd(); ++it) {
            bool ok = false;
            const int index = it.key().toInt(&ok);
            if (!ok || index < 0 || index >= BookmarksManager::SquaresPerSheet)
                continue;
            const BookmarkEntry entry = entryFromJson(it.value().toObject());
            if (entry.configured)
                sheet[index] = entry;
        }
        return sheet;
    };

    const QJsonValue sheetsValue = root.value(QStringLiteral("sheets"));
    if (sheetsValue.isArray()) {
        parsed.found = true;
        const QJsonArray array = sheetsValue.toArray();
        const int count = qMin(array.size(), BookmarksManager::SheetCount);
        for (int i = 0; i < count; ++i)
            parsed.sheets[i] = readSheet(array.at(i).toObject());
        return parsed;
    }

    const QJsonValue bookmarksValue = root.value(QStringLiteral("bookmarks"));
    if (bookmarksValue.isObject()) {
        parsed.found = true;
        parsed.sheets[0] = readSheet(bookmarksValue.toObject());
        return parsed;
    }

    // Formato plano antiguo: { "0": { ... }, "1": { ... } }
    bool hasNumericKeys = false;
    for (auto it = root.constBegin(); it != root.constEnd(); ++it) {
        bool ok = false;
        it.key().toInt(&ok);
        if (ok && it.value().isObject()) {
            hasNumericKeys = true;
            break;
        }
    }
    if (hasNumericKeys) {
        parsed.found = true;
        parsed.sheets[0] = readSheet(root);
    }

    return parsed;
}

QJsonObject sheetToJson(const QVector<BookmarkEntry> &sheet)
{
    QJsonObject object;
    for (int i = 0; i < sheet.size(); ++i) {
        const BookmarkEntry &entry = sheet.at(i);
        if (!entry.configured)
            continue;
        QJsonObject bookmark;
        bookmark.insert(QStringLiteral("icon"), entry.icon);
        bookmark.insert(QStringLiteral("url"), entry.url);
        bookmark.insert(QStringLiteral("label"), entry.label);
        object.insert(QString::number(i), bookmark);
    }
    return object;
}

} // namespace

BookmarksManager::BookmarksManager(QObject *parent)
    : QObject(parent)
    , m_model(new BookmarkModel(this))
    , m_companyName(defaultCompanyName())
{
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    const QString company = settings.value(QStringLiteral("companyName")).toString().trimmed();
    m_companyName = company.isEmpty()
        ? settings.value(QStringLiteral("hotelName"), m_companyName).toString().trimmed()
        : company;
    if (m_companyName.isEmpty())
        m_companyName = defaultCompanyName();
    m_activeSheet = settings.value(QStringLiteral("activeSheet"), 0).toInt();
    if (m_activeSheet < 0 || m_activeSheet >= SheetCount)
        m_activeSheet = 0;

    load();
    refreshModel();
}

QStringList BookmarksManager::iconKeys() const
{
    return {
        QStringLiteral("internet"),
        QStringLiteral("document"),
        QStringLiteral("pdf"),
        QStringLiteral("word"),
        QStringLiteral("excel"),
        QStringLiteral("chart"),
        QStringLiteral("outlook"),
        QStringLiteral("folder"),
        QStringLiteral("photo"),
        QStringLiteral("video"),
        QStringLiteral("sound"),
        QStringLiteral("book"),
    };
}

QString BookmarksManager::dataFilePath() const
{
    return AppPaths::bookmarksFile();
}

void BookmarksManager::setActiveSheet(int sheet)
{
    if (sheet < 0 || sheet >= SheetCount || sheet == m_activeSheet)
        return;

    m_activeSheet = sheet;
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.setValue(QStringLiteral("activeSheet"), m_activeSheet);
    refreshModel();
    emit activeSheetChanged();
}

void BookmarksManager::setCompanyName(const QString &name)
{
    const QString clean = name.trimmed();
    if (clean.isEmpty() || clean == m_companyName)
        return;

    m_companyName = clean;
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.setValue(QStringLiteral("companyName"), m_companyName);
    // Se conserva la clave antigua para que versiones anteriores sigan leyendo el nombre.
    settings.setValue(QStringLiteral("hotelName"), m_companyName);
    save();
    emit companyNameChanged();
}

void BookmarksManager::resetAll()
{
    m_sheets.clear();
    m_sheets.resize(SheetCount);
    for (auto &sheet : m_sheets)
        sheet.resize(SquaresPerSheet);

    m_activeSheet = 0;
    m_companyName = defaultCompanyName();

    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.remove(QStringLiteral("activeSheet"));
    settings.remove(QStringLiteral("companyName"));
    settings.remove(QStringLiteral("hotelName"));

    const QString path = dataFilePath();
    if (QFileInfo::exists(path) && !QFile::remove(path))
        emit error(tr("No se pudo borrar el archivo de marcadores."));

    refreshModel();
    emit activeSheetChanged();
    emit companyNameChanged();
}

void BookmarksManager::load()
{
    m_sheets.clear();
    m_sheets.resize(SheetCount);
    for (auto &sheet : m_sheets)
        sheet.resize(SquaresPerSheet);

    // En una instalación nueva el tablero empieza completamente vacío. Los
    // marcadores solo aparecen cuando el usuario los crea o los importa.
    const QString path = dataFilePath();
    if (!QFileInfo::exists(path))
        return;

    QJsonDocument document;
    QString errorText;
    if (!JsonSupport::readDocument(path, &document, &errorText)) {
        emit error(errorText);
        return;
    }
    if (!document.isObject()) {
        emit error(tr("El archivo de marcadores no es un JSON válido."));
        return;
    }

    const ParsedBookmarks parsed = parseBookmarks(document.object());
    if (parsed.found)
        m_sheets = parsed.sheets;

    if (!parsed.companyName.isEmpty()) {
        m_companyName = parsed.companyName;
        QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
        settings.setValue(QStringLiteral("companyName"), m_companyName);
        settings.setValue(QStringLiteral("hotelName"), m_companyName);
    }
}

void BookmarksManager::save() const
{
    QJsonObject root;
    root.insert(QStringLiteral("app"), QStringLiteral("Gestor de Archivos"));
    root.insert(QStringLiteral("version"), 4);
    root.insert(QStringLiteral("sheetsPerFile"), SheetCount);
    root.insert(QStringLiteral("squaresPerSheet"), SquaresPerSheet);
    root.insert(QStringLiteral("empresa"), m_companyName);
    root.insert(QStringLiteral("hotel"), m_companyName);

    QJsonArray sheets;
    for (const auto &sheet : m_sheets)
        sheets.append(sheetToJson(sheet));
    root.insert(QStringLiteral("sheets"), sheets);

    QString errorText;
    if (!JsonSupport::writeObject(dataFilePath(), root, &errorText))
        emit const_cast<BookmarksManager *>(this)->error(errorText);
}

void BookmarksManager::refreshModel()
{
    if (m_activeSheet < 0 || m_activeSheet >= m_sheets.size())
        return;
    m_model->setEntries(m_sheets.at(m_activeSheet), m_activeSheet * SquaresPerSheet + 1);
}

QVariantMap BookmarksManager::bookmark(int index) const
{
    QVariantMap result;
    result.insert(QStringLiteral("configured"), false);
    if (index < 0 || index >= SquaresPerSheet)
        return result;

    const BookmarkEntry &entry = m_sheets.at(m_activeSheet).at(index);
    if (!entry.configured)
        return result;

    const bool isFile = entry.url.startsWith(QStringLiteral("file:"), Qt::CaseInsensitive);
    result.insert(QStringLiteral("configured"), true);
    result.insert(QStringLiteral("icon"), entry.icon);
    result.insert(QStringLiteral("url"), entry.url);
    result.insert(QStringLiteral("label"), entry.label);
    result.insert(QStringLiteral("isFile"), isFile);
    result.insert(QStringLiteral("path"),
                  isFile ? QUrl(entry.url).toLocalFile() : QString());
    return result;
}

QString BookmarksManager::saveBookmark(int index,
                                       const QString &icon,
                                       const QString &urlText,
                                       const QString &pathText,
                                       const QString &label)
{
    if (index < 0 || index >= SquaresPerSheet)
        return tr("El botón seleccionado no es válido.");

    const QString urlValue = urlText.trimmed();
    const QString pathValue = pathText.trimmed();

    if (!urlValue.isEmpty() && !pathValue.isEmpty())
        return tr("Rellena solo uno de los dos campos: Enlace URL o Ruta de archivo.");

    QString url;
    if (!urlValue.isEmpty()) {
        QString normalized = urlValue;

        // Si se escribe un dominio sin esquema (por ejemplo www.ejemplo.com)
        // se completa con https:// para poder abrirlo con el navegador.
        if (!normalized.contains(QStringLiteral("://"))) {
            const QRegularExpression windowsPath(
                QStringLiteral("^[A-Za-z]:[\\\\/]"));
            if (normalized.startsWith(QLatin1Char('/'))
                || normalized.startsWith(QLatin1Char('~'))
                || windowsPath.match(normalized).hasMatch()) {
                return tr("Esa dirección parece una ruta de archivo. "
                          "Escríbela en el campo Ruta de archivo.");
            }
            normalized.prepend(QStringLiteral("https://"));
        }

        const QUrl parsed(normalized);
        const QString scheme = parsed.scheme().toLower();
        if (scheme != QStringLiteral("http") && scheme != QStringLiteral("https"))
            return tr("En el campo Enlace URL solo se admiten direcciones http:// o https://.");
        url = normalized;
    } else if (!pathValue.isEmpty()) {
        url = pathToFileUrl(pathValue);
        if (url.isEmpty())
            return tr("La ruta de archivo no es válida.");
    } else {
        return tr("Introduce un Enlace URL o una Ruta de archivo.");
    }

    BookmarkEntry entry;
    entry.configured = true;
    entry.icon = BookmarkModel::normalizeIcon(icon.trimmed());
    entry.url = url;
    entry.label = label.trimmed();
    if (entry.label.isEmpty())
        entry.label = defaultLabel(url, pathValue);

    m_sheets[m_activeSheet][index] = entry;
    m_model->updateEntry(index, entry);
    save();
    return {};
}

void BookmarksManager::deleteBookmark(int index)
{
    if (index < 0 || index >= SquaresPerSheet)
        return;
    m_sheets[m_activeSheet][index] = BookmarkEntry();
    m_model->updateEntry(index, BookmarkEntry());
    save();
}

void BookmarksManager::openBookmark(int index)
{
    if (index < 0 || index >= SquaresPerSheet)
        return;

    const BookmarkEntry &entry = m_sheets.at(m_activeSheet).at(index);
    if (!entry.configured)
        return;

    const QUrl url(entry.url);

    if (url.isLocalFile() && !QFileInfo::exists(url.toLocalFile())) {
        emit error(tr("El archivo o la carpeta «%1» ya no existe en esta ruta:\n%2")
                       .arg(entry.label, QDir::toNativeSeparators(url.toLocalFile())));
        return;
    }

    if (!url.isValid() || !QDesktopServices::openUrl(url)) {
        emit error(tr("No se pudo abrir «%1».").arg(entry.label));
    }
}

void BookmarksManager::reorderActiveSheet()
{
    auto &sheet = m_sheets[m_activeSheet];

    QVector<QPair<int, BookmarkEntry>> bookmarks;
    for (int i = 0; i < sheet.size(); ++i) {
        if (sheet.at(i).configured)
            bookmarks.append({i, sheet.at(i)});
    }

    if (bookmarks.size() < 2) {
        emit info(tr("Esta hoja no tiene marcadores suficientes para ordenar."));
        return;
    }

    QCollator collator(QLocale(QLocale::Spanish, QLocale::Spain));
    collator.setNumericMode(true);
    collator.setCaseSensitivity(Qt::CaseInsensitive);

    std::sort(bookmarks.begin(), bookmarks.end(), [&collator](const auto &a, const auto &b) {
        const int byLabel = collator.compare(a.second.label, b.second.label);
        if (byLabel != 0)
            return byLabel < 0;
        return collator.compare(a.second.url, b.second.url) < 0;
    });

    QVector<BookmarkEntry> ordered(SquaresPerSheet);
    for (int i = 0; i < bookmarks.size(); ++i)
        ordered[i] = bookmarks.at(i).second;

    sheet = ordered;
    refreshModel();
    save();
    emit info(tr("Marcadores ordenados alfabéticamente (A-Z) por su etiqueta."));
}

void BookmarksManager::exportTo(const QUrl &fileUrl)
{
    QString path = JsonSupport::localPath(fileUrl);
    if (path.isEmpty()) {
        emit error(tr("No se seleccionó ningún archivo de destino."));
        return;
    }
    if (QFileInfo(path).suffix().isEmpty())
        path += QStringLiteral(".json");

    QJsonObject root;
    root.insert(QStringLiteral("app"), QStringLiteral("Gestor de Archivos"));
    root.insert(QStringLiteral("version"), 4);
    root.insert(QStringLiteral("sheetsPerFile"), SheetCount);
    root.insert(QStringLiteral("squaresPerSheet"), SquaresPerSheet);
    root.insert(QStringLiteral("empresa"), m_companyName);
    root.insert(QStringLiteral("hotel"), m_companyName);
    root.insert(QStringLiteral("exportedAt"),
                QDateTime::currentDateTimeUtc().toString(Qt::ISODate));

    QJsonArray sheets;
    for (const auto &sheet : m_sheets)
        sheets.append(sheetToJson(sheet));
    root.insert(QStringLiteral("sheets"), sheets);

    QString errorText;
    if (!JsonSupport::writeObject(path, root, &errorText)) {
        emit error(errorText);
        return;
    }

    emit info(tr("Marcadores exportados en %1").arg(QDir::toNativeSeparators(path)));
}

void BookmarksManager::importFrom(const QUrl &fileUrl)
{
    const QString path = JsonSupport::localPath(fileUrl);
    if (path.isEmpty()) {
        emit error(tr("No se seleccionó ningún archivo para importar."));
        return;
    }

    QJsonDocument document;
    QString errorText;
    if (!JsonSupport::readDocument(path, &document, &errorText)) {
        emit error(errorText);
        return;
    }
    if (!document.isObject()) {
        emit error(tr("El archivo no es un JSON válido."));
        return;
    }

    const ParsedBookmarks parsed = parseBookmarks(document.object());
    if (!parsed.found) {
        emit error(tr("El archivo no contiene marcadores válidos."));
        return;
    }

    int imported = 0;
    for (int sheetIndex = 0; sheetIndex < parsed.sheets.size(); ++sheetIndex) {
        const auto &source = parsed.sheets.at(sheetIndex);
        for (int i = 0; i < source.size(); ++i) {
            if (!source.at(i).configured)
                continue;
            m_sheets[sheetIndex][i] = source.at(i);
            ++imported;
        }
    }

    if (imported == 0) {
        emit error(tr("No se ha encontrado ningún marcador válido en el archivo."));
        return;
    }

    if (!parsed.companyName.isEmpty()) {
        m_companyName = parsed.companyName;
        QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
        settings.setValue(QStringLiteral("companyName"), m_companyName);
        settings.setValue(QStringLiteral("hotelName"), m_companyName);
        emit companyNameChanged();
    }

    refreshModel();
    save();
    emit info(tr("Importados %1 marcador(es).").arg(imported));
}

QString BookmarksManager::pathToFileUrl(const QString &path) const
{
    QString value = path.trimmed();
    if (value.isEmpty())
        return {};

    if (value.startsWith(QStringLiteral("file:"), Qt::CaseInsensitive)) {
        const QUrl url(value);
        return url.isValid() ? url.toString() : QString();
    }

    if (value.startsWith(QLatin1Char('~')))
        value = QDir::homePath() + value.mid(1);

    value = QDir::fromNativeSeparators(value);
    QFileInfo info(value);
    if (info.isRelative())
        value = QDir::current().absoluteFilePath(value);

    return QUrl::fromLocalFile(QDir::cleanPath(value)).toString();
}

QString BookmarksManager::fileUrlToPath(const QString &url) const
{
    const QUrl parsed(url);
    if (parsed.isLocalFile())
        return parsed.toLocalFile();
    return url;
}

QString BookmarksManager::iconSource(const QString &icon) const
{
    return BookmarkModel::resolveIconSource(icon);
}

QString BookmarksManager::iconLabel(const QString &icon) const
{
    static const QHash<QString, QString> labels = {
        {QStringLiteral("internet"), tr("Internet")},
        {QStringLiteral("document"), tr("Documento")},
        {QStringLiteral("pdf"), tr("PDF")},
        {QStringLiteral("word"), tr("Word")},
        {QStringLiteral("excel"), tr("Excel")},
        {QStringLiteral("chart"), tr("Gráfico")},
        {QStringLiteral("outlook"), tr("Outlook")},
        {QStringLiteral("folder"), tr("Carpeta")},
        {QStringLiteral("photo"), tr("Foto")},
        {QStringLiteral("video"), tr("Vídeo")},
        {QStringLiteral("sound"), tr("Sonido")},
        {QStringLiteral("book"), tr("Libro")},
    };
    return labels.value(icon, icon);
}

QString BookmarksManager::suggestedExportName() const
{
    return QStringLiteral("marcadores-v6-%1.json")
        .arg(QDate::currentDate().toString(QStringLiteral("yyyy-MM-dd")));
}

QString BookmarksManager::defaultLabel(const QString &url, const QString &path)
{
    if (!path.trimmed().isEmpty()) {
        const QString name = QFileInfo(path.trimmed()).fileName();
        if (!name.isEmpty())
            return name;
    }

    const QUrl parsed(url);
    QString name = parsed.fileName();
    if (name.isEmpty())
        name = parsed.host();
    if (name.isEmpty())
        name = url;
    return name;
}

int BookmarksManager::configuredCount() const
{
    int total = 0;
    for (const auto &sheet : m_sheets) {
        for (const auto &entry : sheet) {
            if (entry.configured)
                ++total;
        }
    }
    return total;
}
