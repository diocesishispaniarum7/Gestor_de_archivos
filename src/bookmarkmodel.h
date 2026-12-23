#pragma once

#include <QAbstractListModel>
#include <QString>
#include <QVector>

/* Un marcador del tablero. Si "configured" es false, la casilla está vacía. */
struct BookmarkEntry
{
    QString icon;
    QString url;
    QString label;
    bool configured = false;
};

/* Modelo de las 24 casillas de la hoja activa. */
class BookmarkModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY countChanged)

public:
    enum Roles {
        NumberRole = Qt::UserRole + 1,
        ConfiguredRole,
        IconRole,
        IconSourceRole,
        IconTextRole,
        LabelRole,
        UrlRole
    };

    explicit BookmarkModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const { return m_entries.size(); }

    void setEntries(const QVector<BookmarkEntry> &entries, int firstNumber);
    void updateEntry(int row, const BookmarkEntry &entry);

    /* Devuelve la ruta del PNG incorporado para un icono conocido o la URL
       de una imagen personalizada. Vacío si el icono es un emoji/texto. */
    static QString resolveIconSource(const QString &icon);
    static QString normalizeIcon(const QString &icon);

signals:
    void countChanged();

private:
    QVector<BookmarkEntry> m_entries;
    int m_firstNumber = 1;
};
