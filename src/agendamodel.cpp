#include "agendamodel.h"

#include <QChar>
#include <QHash>
#include <QString>

#include <algorithm>

namespace {

/* Minúsculas y sin acentos, para que la búsqueda no dependa de tildes. */
QString foldText(const QString &text)
{
    QString folded = text.normalized(QString::NormalizationForm_D).toCaseFolded();
    QString result;
    result.reserve(folded.size());
    for (const QChar &character : folded) {
        if (character.category() != QChar::Mark_NonSpacing)
            result.append(character);
    }
    return result;
}

QString searchTextFor(const AgendaEntry &entry)
{
    return foldText(entry.company + QLatin1Char(' ') + entry.person + QLatin1Char(' ')
                    + entry.phone + QLatin1Char(' ') + entry.phone2 + QLatin1Char(' ')
                    + entry.email);
}

} // namespace

AgendaModel::AgendaModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int AgendaModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_rows.size();
}

QVariant AgendaModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_rows.size())
        return {};

    const Row &row = m_rows.at(index.row());

    if (row.group) {
        switch (role) {
        case IdRole:
            return QString();
        case IsGroupRole:
            return true;
        case GroupKeyRole:
            return row.groupKey;
        case CompanyRole:
            return row.company;
        case CompanyValueRole:
            return row.companyValue;
        case PersonRole:
        case PhoneRole:
        case Phone2Role:
        case EmailRole:
            return QString();
        case EntryIndexRole:
            return -1;
        case ContactCountRole:
            return row.contactCount;
        case ContactTotalRole:
            return row.contactTotal;
        case CollapsedRole:
            return row.collapsed;
        case SearchTextRole:
            return foldText(row.company);
        default:
            return {};
        }
    }

    if (row.entryIndex < 0 || row.entryIndex >= m_entries.size())
        return {};

    const AgendaEntry &entry = m_entries.at(row.entryIndex);

    switch (role) {
    case IdRole:
        return entry.id;
    case IsGroupRole:
        return false;
    case GroupKeyRole:
        return row.groupKey;
    case CompanyRole:
        return entry.company;
    case CompanyValueRole:
        return entry.company;
    case PersonRole:
        return entry.person;
    case PhoneRole:
        return entry.phone;
    case Phone2Role:
        return entry.phone2;
    case EmailRole:
        return entry.email;
    case EntryIndexRole:
        return row.entryIndex;
    case ContactCountRole:
    case ContactTotalRole:
        return 0;
    case CollapsedRole:
        return false;
    case SearchTextRole:
        return searchTextFor(entry);
    default:
        return {};
    }
}

QHash<int, QByteArray> AgendaModel::roleNames() const
{
    return {
        {IdRole, "contactId"},
        {IsGroupRole, "isGroup"},
        {GroupKeyRole, "groupKey"},
        {CompanyRole, "company"},
        {CompanyValueRole, "companyValue"},
        {PersonRole, "person"},
        {PhoneRole, "phone"},
        {Phone2Role, "phone2"},
        {EmailRole, "email"},
        {EntryIndexRole, "entryIndex"},
        {ContactCountRole, "contactCount"},
        {ContactTotalRole, "contactTotal"},
        {CollapsedRole, "collapsed"},
        {SearchTextRole, "searchText"},
    };
}

void AgendaModel::setFilter(const QString &filter)
{
    if (filter == m_filter)
        return;

    m_filter = filter;

    /* Al buscar se despliegan todas las empresas, como en el gestor antiguo. */
    if (!filter.trimmed().isEmpty())
        m_collapsed.clear();

    beginResetModel();
    rebuildRows();
    endResetModel();

    emit filterChanged();
    emit countChanged();
}

void AgendaModel::setEntries(const QVector<AgendaEntry> &entries)
{
    beginResetModel();
    m_entries = entries;
    m_collapsed.clear();
    rebuildRows();
    endResetModel();

    emit countChanged();
}

AgendaEntry AgendaModel::entryAt(int entryIndex) const
{
    if (entryIndex < 0 || entryIndex >= m_entries.size())
        return {};
    return m_entries.at(entryIndex);
}

void AgendaModel::replaceEntry(int entryIndex, const AgendaEntry &entry)
{
    if (entryIndex < 0 || entryIndex >= m_entries.size())
        return;

    beginResetModel();
    m_entries[entryIndex] = entry;
    rebuildRows();
    endResetModel();

    emit countChanged();
}

void AgendaModel::append(const AgendaEntry &entry)
{
    beginResetModel();
    m_entries.append(entry);
    m_collapsed.clear();
    rebuildRows();
    endResetModel();

    emit countChanged();
}

void AgendaModel::removeEntry(int entryIndex)
{
    if (entryIndex < 0 || entryIndex >= m_entries.size())
        return;

    beginResetModel();
    m_entries.removeAt(entryIndex);
    rebuildRows();
    endResetModel();

    emit countChanged();
}

void AgendaModel::toggleGroup(const QString &groupKey)
{
    if (groupKey.isEmpty())
        return;

    if (!m_collapsed.remove(groupKey))
        m_collapsed.insert(groupKey);

    beginResetModel();
    rebuildRows();
    endResetModel();

    emit countChanged();
}

void AgendaModel::collapseAll()
{
    m_collapsed.clear();
    for (const AgendaEntry &entry : m_entries)
        m_collapsed.insert(groupKeyFor(entry.company));

    beginResetModel();
    rebuildRows();
    endResetModel();

    emit countChanged();
}

void AgendaModel::expandAll()
{
    if (m_collapsed.isEmpty())
        return;

    m_collapsed.clear();

    beginResetModel();
    rebuildRows();
    endResetModel();

    emit countChanged();
}

QString AgendaModel::groupKeyFor(const QString &company) const
{
    const QString trimmed = company.trimmed();
    if (trimmed.isEmpty())
        return QStringLiteral("\u0001sin-empresa");
    return foldText(trimmed);
}

void AgendaModel::rebuildRows()
{
    m_rows.clear();
    m_visibleContacts.clear();
    m_groupCount = 0;

    const QString needle = foldText(m_filter.trimmed());

    struct Group
    {
        QString key;
        QString name;
        QString rawName;
        QVector<int> all;
        QVector<int> shown;
    };

    QVector<Group> groups;
    QHash<QString, int> indexByKey;

    for (int i = 0; i < m_entries.size(); ++i) {
        const AgendaEntry &entry = m_entries.at(i);
        const QString key = groupKeyFor(entry.company);

        int groupIndex = indexByKey.value(key, -1);
        if (groupIndex < 0) {
            Group group;
            group.key = key;
            group.rawName = entry.company.trimmed();
            group.name = group.rawName.isEmpty() ? tr("Sin empresa") : group.rawName;
            groupIndex = groups.size();
            groups.append(group);
            indexByKey.insert(key, groupIndex);
        }

        groups[groupIndex].all.append(i);
        if (needle.isEmpty() || searchTextFor(entry).contains(needle))
            groups[groupIndex].shown.append(i);
    }

    std::sort(groups.begin(), groups.end(), [](const Group &left, const Group &right) {
        return foldText(left.name) < foldText(right.name);
    });

    for (Group &group : groups) {
        if (group.shown.isEmpty())
            continue;

        std::sort(group.shown.begin(), group.shown.end(), [this](int left, int right) {
            const AgendaEntry &leftEntry = m_entries.at(left);
            const AgendaEntry &rightEntry = m_entries.at(right);

            const int byPerson = foldText(leftEntry.person)
                                     .compare(foldText(rightEntry.person));
            if (byPerson != 0)
                return byPerson < 0;

            return foldText(leftEntry.phone) < foldText(rightEntry.phone);
        });

        Row groupRow;
        groupRow.group = true;
        groupRow.groupKey = group.key;
        groupRow.company = group.name;
        groupRow.companyValue = group.rawName;
        groupRow.contactCount = group.shown.size();
        groupRow.contactTotal = group.all.size();
        groupRow.collapsed = m_collapsed.contains(group.key);
        m_rows.append(groupRow);
        ++m_groupCount;

        m_visibleContacts += group.shown;

        if (groupRow.collapsed)
            continue;

        for (int entryIndex : group.shown) {
            Row contactRow;
            contactRow.group = false;
            contactRow.entryIndex = entryIndex;
            contactRow.groupKey = group.key;
            contactRow.company = group.name;
            m_rows.append(contactRow);
        }
    }
}
