#include "appsettings.h"

#include "apppaths.h"

#include <QCoreApplication>
#include <QSettings>
#include <QtGlobal>

AppSettings::AppSettings(QObject *parent)
    : QObject(parent)
{
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    m_setupCompleted = settings.value(QStringLiteral("setupCompleted"), false).toBool();
}

QString AppSettings::version() const
{
    const QString value = QCoreApplication::applicationVersion();
    return value.isEmpty() ? QStringLiteral("1.0.0") : value;
}

QString AppSettings::qtVersion() const
{
    return QString::fromLatin1(qVersion());
}

QString AppSettings::developer() const
{
    return QStringLiteral("Juan Miguel Martin");
}

QString AppSettings::email() const
{
    return QStringLiteral("diocesis.hispaniarum7@gmail.com");
}

bool AppSettings::portableActive() const
{
    return AppPaths::isPortableActive();
}

QString AppSettings::dataLocation() const
{
    return AppPaths::dataDirectory();
}

QString AppSettings::settingsLocation() const
{
    return AppPaths::configFile();
}

void AppSettings::completeSetup()
{
    if (m_setupCompleted)
        return;

    m_setupCompleted = true;
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.setValue(QStringLiteral("setupCompleted"), true);
    emit setupCompletedChanged();
}

void AppSettings::resetSetup()
{
    QSettings settings(AppPaths::configFile(), QSettings::IniFormat);
    settings.remove(QStringLiteral("setupCompleted"));

    if (!m_setupCompleted)
        return;

    m_setupCompleted = false;
    emit setupCompletedChanged();
}
