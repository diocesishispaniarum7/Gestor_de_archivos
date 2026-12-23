#include "bookmarkmodel.h"

#include <QHash>
#include <QUrl>

namespace {

const QHash<QString, QString> &iconFiles()
{
    static const QHash<QString, QString> files = {
        {QStringLiteral("internet"), QStringLiteral("Internet")},
        {QStringLiteral("document"), QStringLiteral("Document")},
        {QStringLiteral("pdf"), QStringLiteral("PDF")},
        {QStringLiteral("word"), QStringLiteral("Word")},
        {QStringLiteral("excel"), QStringLiteral("Excel")},
        {QStringLiteral("chart"), QStringLiteral("Chart")},
        {QStringLiteral("outlook"), QStringLiteral("Outlook")},
        {QStringLiteral("folder"), QStringLiteral("Folder")},
        {QStringLiteral("photo"), QStringLiteral("Photo")},
        {QStringLiteral("video"), QStringLiteral("Video")},
        {QStringLiteral("sound"), QStringLiteral("Sound")},
        {QStringLiteral("book"), QStringLiteral("Book")},
    };
    return files;
}

const QHash<QString, QString> &legacyIcons()
{
    static const QHash<QString, QString> icons = {
        {QStringLiteral("\U0001F310"), QStringLiteral("internet")},
        {QStringLiteral("\U0001F517"), QStringLiteral("internet")},
        {QStringLiteral("\U0001F4C4"), QStringLiteral("document")},
        {QStringLiteral("\U0001F4CB"), QStringLiteral("document")},
        {QStringLiteral("\U0001F4DD"), QStringLiteral("word")},
        {QStringLiteral("\U0001F4CA"), QStringLiteral("chart")},
        {QStringLiteral("\U0001F4C8"), QStringLiteral("chart")},
        {QStringLiteral("\U0001F5BC"), QStringLiteral("photo")},
        {QStringLiteral("\U0001F3AC"), QStringLiteral("video")},
        {QStringLiteral("\U0001F3B5"), QStringLiteral("sound")},
        {QStringLiteral("\U0001F4BC"), QStringLiteral("outlook")},
        {QStringLiteral("\U0001F4E7"), QStringLiteral("outlook")},
        {QStringLiteral("\U0001F4C1"), QStringLiteral("folder")},
        {QStringLiteral("\U0001F5C2"), QStringLiteral("folder")},
        {QStringLiteral("\u2B50"), QStringLiteral("book")},
    };
    return icons;
}

} // namespace

BookmarkModel::BookmarkModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int BookmarkModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_entries.size();
}

QVariant BookmarkModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size())
        return {};

    const BookmarkEntry &entry = m_entries.at(index.row());

    switch (role) {
    case NumberRole:
        return m_firstNumber + index.row();
    case ConfiguredRole:
        return entry.configured;
    case IconRole:
        return entry.configured ? entry.icon : QString();
    case IconSourceRole:
        return entry.configured ? resolveIconSource(entry.icon) : QString();
    case IconTextRole: {
        if (!entry.configured)
            return QStringLiteral("+");
        return resolveIconSource(entry.icon).isEmpty() ? entry.icon : QString();
    }
    case LabelRole:
        return entry.configured ? entry.label : QStringLiteral("Añadir");
    case UrlRole:
        return entry.configured ? entry.url : QString();
    default:
        return {};
    }
}

QHash<int, QByteArray> BookmarkModel::roleNames() const
{
    return {
        {NumberRole, "number"},
        {ConfiguredRole, "configured"},
        {IconRole, "icon"},
        {IconSourceRole, "iconSource"},
        {IconTextRole, "iconText"},
        {LabelRole, "label"},
        {UrlRole, "url"},
    };
}

void BookmarkModel::setEntries(const QVector<BookmarkEntry> &entries, int firstNumber)
{
    beginResetModel();
    m_entries = entries;
    while (m_entries.size() < 24)
        m_entries.append(BookmarkEntry());
    if (m_entries.size() > 24)
        m_entries.resize(24);
    m_firstNumber = firstNumber;
    endResetModel();
    emit countChanged();
}

void BookmarkModel::updateEntry(int row, const BookmarkEntry &entry)
{
    if (row < 0 || row >= m_entries.size())
        return;
    m_entries[row] = entry;
    const QModelIndex idx = index(row, 0);
    emit dataChanged(idx, idx);
}

QString BookmarkModel::resolveIconSource(const QString &icon)
{
    if (icon.isEmpty())
        return {};

    const auto &files = iconFiles();
    if (files.contains(icon)) {
        return QStringLiteral("qrc:/qt/qml/Gestor_de_archivos/assets/icons/%1.png")
            .arg(files.value(icon));
    }

    const QString lower = icon.toLower();
    if (lower.startsWith(QStringLiteral("http://"))
        || lower.startsWith(QStringLiteral("https://"))
        || lower.startsWith(QStringLiteral("file:"))
        || lower.startsWith(QStringLiteral("data:image/"))) {
        return icon;
    }

    return {};
}

QString BookmarkModel::normalizeIcon(const QString &icon)
{
    if (icon.isEmpty())
        return QStringLiteral("internet");

    if (iconFiles().contains(icon))
        return icon;

    QString clean = icon;
    clean.remove(QChar(0xFE0F));
    for (auto it = legacyIcons().cbegin(); it != legacyIcons().cend(); ++it) {
        QString legacy = it.key();
        legacy.remove(QChar(0xFE0F));
        if (it.key() == icon || legacy == clean)
            return it.value();
    }

    return icon;
}
