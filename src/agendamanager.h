#pragma once

#include "agendamodel.h"

#include <QObject>
#include <QString>
#include <QUrl>

/* Agenda telefónica: contactos, búsqueda, importación y exportación. */
class AgendaManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(AgendaModel *model READ model CONSTANT)
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(int groupCount READ groupCount NOTIFY countChanged)
    Q_PROPERTY(QString filter READ filter WRITE setFilter NOTIFY filterChanged)
    Q_PROPERTY(QString dataFilePath READ dataFilePath CONSTANT)

public:
    explicit AgendaManager(QObject *parent = nullptr);

    AgendaModel *model() const { return m_model; }
    int count() const { return m_model->totalCount(); }
    int groupCount() const { return m_model->groupCount(); }
    QString filter() const { return m_model->filter(); }
    void setFilter(const QString &filter);
    QString dataFilePath() const;

public slots:
    Q_INVOKABLE QVariantMap contact(int entryIndex) const;
    Q_INVOKABLE QString saveContact(int entryIndex,
                                    const QString &company,
                                    const QString &person,
                                    const QString &phone,
                                    const QString &phone2,
                                    const QString &email);
    Q_INVOKABLE void deleteContact(int entryIndex);
    Q_INVOKABLE void callContact(int entryIndex);
    Q_INVOKABLE void emailContact(int entryIndex);
    Q_INVOKABLE void toggleGroup(const QString &groupKey);
    Q_INVOKABLE void collapseAll();
    Q_INVOKABLE void expandAll();
    Q_INVOKABLE void resetAll();

    Q_INVOKABLE void exportTo(const QUrl &fileUrl);
    Q_INVOKABLE void importFrom(const QUrl &fileUrl);
    Q_INVOKABLE QString suggestedExportName() const;

signals:
    void countChanged();
    void filterChanged();
    void info(const QString &message);
    void error(const QString &message);

private:
    void load();
    void save() const;
    void applyEntries(const QVector<AgendaEntry> &entries);

    AgendaModel *m_model = nullptr;
};
