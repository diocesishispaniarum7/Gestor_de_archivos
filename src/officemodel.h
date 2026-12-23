#pragma once

#include <QAbstractListModel>
#include <QString>
#include <QUrl>
#include <QVariantList>
#include <QVector>

/* Entrada del explorador de Oficina. */
struct OfficeEntry
{
    QString name;
    QString relativePath;
    QString absolutePath;
    bool isDir = false;
    qint64 size = 0;
    QString extension;
    QString badgeText;
    QString badgeColor;
};

class OfficeModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QString rootPath READ rootPath NOTIFY rootPathChanged)
    Q_PROPERTY(QString rootName READ rootName NOTIFY rootPathChanged)
    Q_PROPERTY(bool hasRoot READ hasRoot NOTIFY rootPathChanged)
    Q_PROPERTY(QString currentPath READ currentPath NOTIFY currentPathChanged)
    Q_PROPERTY(QString relativePath READ relativePath NOTIFY currentPathChanged)
    Q_PROPERTY(QString currentName READ currentName NOTIFY currentPathChanged)
    Q_PROPERTY(bool canGoUp READ canGoUp NOTIFY currentPathChanged)
    Q_PROPERTY(QVariantList breadcrumb READ breadcrumb NOTIFY currentPathChanged)
    Q_PROPERTY(QString filter READ filter WRITE setFilter NOTIFY filterChanged)
    Q_PROPERTY(int count READ count NOTIFY countChanged)

public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        RelativePathRole,
        AbsolutePathRole,
        IsDirRole,
        SizeRole,
        SizeTextRole,
        ExtensionRole,
        BadgeTextRole,
        BadgeColorRole
    };

    explicit OfficeModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString rootPath() const { return m_rootPath; }
    QString rootName() const;
    bool hasRoot() const { return !m_rootPath.isEmpty(); }
    QString currentPath() const { return m_currentPath; }
    QString relativePath() const { return m_relativePath; }
    QString currentName() const;
    bool canGoUp() const { return !m_relativePath.isEmpty(); }
    QVariantList breadcrumb() const;
    QString filter() const { return m_filter; }
    void setFilter(const QString &filter);
    int count() const { return m_visibleEntries.size(); }

public slots:
    Q_INVOKABLE bool setRootFolder(const QUrl &folderUrl);
    Q_INVOKABLE bool setRootPath(const QString &path);
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void goHome();
    Q_INVOKABLE void goUp();
    Q_INVOKABLE void navigateTo(const QString &relativePath);
    Q_INVOKABLE void openIndex(int row);
    Q_INVOKABLE void revealIndex(int row);
    Q_INVOKABLE void saveCopyIndex(int row, const QUrl &targetUrl);
    Q_INVOKABLE QString parentFolderPath() const;
    Q_INVOKABLE QUrl rootFolderUrl() const;
    Q_INVOKABLE void clearRoot();

signals:
    void rootPathChanged();
    void currentPathChanged();
    void filterChanged();
    void countChanged();
    void info(const QString &message);
    void error(const QString &message);

private:
    void loadRootFromSettings();
    void rebuildEntries();
    void rebuildVisibleEntries();
    bool resolveInsideRoot(const QString &relative, QString *absolute) const;
    OfficeEntry entryAt(int row) const;
    static QString formatSize(qint64 bytes);
    static QString badgeForExtension(const QString &extension, QString *color);

    QString m_rootPath;
    QString m_currentPath;
    QString m_relativePath;
    QString m_filter;
    QVector<OfficeEntry> m_allEntries;
    QVector<OfficeEntry> m_visibleEntries;
};
