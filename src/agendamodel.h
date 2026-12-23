#pragma once

#include <QAbstractListModel>
#include <QSet>
#include <QString>
#include <QVector>

/* Un contacto de la agenda telefónica. */
struct AgendaEntry
{
    QString id;
    QString company;
    QString person;
    QString phone;
    QString phone2;
    QString email;
};

/*
   Modelo de la agenda agrupado por empresa. Genera filas de dos tipos:
   cabeceras de empresa (plegables) y contactos. El filtro de búsqueda se
   aplica a los contactos y conserva la agrupación.
*/
class AgendaModel : public QAbstractListModel
{
    Q_OBJECT
    // Contactos que coinciden con el filtro y empresas con resultados visibles.
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(int groupCount READ groupCount NOTIFY countChanged)
    Q_PROPERTY(QString filter READ filter WRITE setFilter NOTIFY filterChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        IsGroupRole,
        GroupKeyRole,
        CompanyRole,
        CompanyValueRole,
        PersonRole,
        PhoneRole,
        Phone2Role,
        EmailRole,
        EntryIndexRole,
        ContactCountRole,
        ContactTotalRole,
        CollapsedRole,
        SearchTextRole
    };

    explicit AgendaModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const { return m_visibleContacts.size(); }
    int groupCount() const { return m_groupCount; }
    int totalCount() const { return m_entries.size(); }
    QString filter() const { return m_filter; }

    void setFilter(const QString &filter);
    void setEntries(const QVector<AgendaEntry> &entries);

    AgendaEntry entryAt(int entryIndex) const;
    void replaceEntry(int entryIndex, const AgendaEntry &entry);
    void append(const AgendaEntry &entry);
    void removeEntry(int entryIndex);

    Q_INVOKABLE void toggleGroup(const QString &groupKey);
    Q_INVOKABLE void collapseAll();
    Q_INVOKABLE void expandAll();

    const QVector<AgendaEntry> &entries() const { return m_entries; }

signals:
    void countChanged();
    void filterChanged();

private:
    struct Row
    {
        bool group = false;
        int entryIndex = -1;
        QString groupKey;
        QString company;
        QString companyValue;
        int contactCount = 0;
        int contactTotal = 0;
        bool collapsed = false;
    };

    void rebuildRows();
    QString groupKeyFor(const QString &company) const;

    QVector<AgendaEntry> m_entries;
    QVector<Row> m_rows;
    QVector<int> m_visibleContacts;
    QSet<QString> m_collapsed;
    QString m_filter;
    int m_groupCount = 0;
};
