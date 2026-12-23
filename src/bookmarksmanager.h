#pragma once

#include "bookmarkmodel.h"

#include <QObject>
#include <QStringList>
#include <QUrl>
#include <QVector>

class BookmarksManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(BookmarkModel *model READ model CONSTANT)
    Q_PROPERTY(int activeSheet READ activeSheet WRITE setActiveSheet NOTIFY activeSheetChanged)
    Q_PROPERTY(int sheetCount READ sheetCount CONSTANT)
    Q_PROPERTY(int squaresPerSheet READ squaresPerSheet CONSTANT)
    Q_PROPERTY(QString companyName READ companyName WRITE setCompanyName NOTIFY companyNameChanged)
    Q_PROPERTY(QStringList iconKeys READ iconKeys CONSTANT)
    Q_PROPERTY(QString dataFilePath READ dataFilePath CONSTANT)

public:
    static constexpr int SheetCount = 3;
    static constexpr int SquaresPerSheet = 24;

    explicit BookmarksManager(QObject *parent = nullptr);

    BookmarkModel *model() const { return m_model; }
    int activeSheet() const { return m_activeSheet; }
    int sheetCount() const { return SheetCount; }
    int squaresPerSheet() const { return SquaresPerSheet; }
    QString companyName() const { return m_companyName; }
    QStringList iconKeys() const;
    QString dataFilePath() const;

    void setActiveSheet(int sheet);

public slots:
    void setCompanyName(const QString &name);
    void resetAll();

    Q_INVOKABLE QVariantMap bookmark(int index) const;
    Q_INVOKABLE QString saveBookmark(int index,
                                     const QString &icon,
                                     const QString &urlText,
                                     const QString &pathText,
                                     const QString &label);
    Q_INVOKABLE void deleteBookmark(int index);
    Q_INVOKABLE void openBookmark(int index);
    Q_INVOKABLE void reorderActiveSheet();

    Q_INVOKABLE void exportTo(const QUrl &fileUrl);
    Q_INVOKABLE void importFrom(const QUrl &fileUrl);

    Q_INVOKABLE QString pathToFileUrl(const QString &path) const;
    Q_INVOKABLE QString fileUrlToPath(const QString &url) const;
    Q_INVOKABLE QString iconSource(const QString &icon) const;
    Q_INVOKABLE QString iconLabel(const QString &icon) const;
    Q_INVOKABLE QString suggestedExportName() const;

signals:
    void activeSheetChanged();
    void companyNameChanged();
    void info(const QString &message);
    void error(const QString &message);

private:
    void load();
    void save() const;
    void refreshModel();
    int configuredCount() const;
    static QString defaultLabel(const QString &url, const QString &path);

    BookmarkModel *m_model = nullptr;
    QVector<QVector<BookmarkEntry>> m_sheets;
    int m_activeSheet = 0;
    QString m_companyName;
};
