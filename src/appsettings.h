#pragma once

#include <QObject>
#include <QString>

/* Configuración general y datos de la aplicación expuestos a QML. */
class AppSettings : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool setupCompleted READ setupCompleted NOTIFY setupCompletedChanged)
    Q_PROPERTY(QString version READ version CONSTANT)
    Q_PROPERTY(QString qtVersion READ qtVersion CONSTANT)
    Q_PROPERTY(QString developer READ developer CONSTANT)
    Q_PROPERTY(QString email READ email CONSTANT)
    Q_PROPERTY(bool portableActive READ portableActive CONSTANT)
    Q_PROPERTY(QString dataLocation READ dataLocation CONSTANT)
    Q_PROPERTY(QString settingsLocation READ settingsLocation CONSTANT)

public:
    explicit AppSettings(QObject *parent = nullptr);

    bool setupCompleted() const { return m_setupCompleted; }
    QString version() const;
    QString qtVersion() const;
    QString developer() const;
    QString email() const;
    bool portableActive() const;
    QString dataLocation() const;
    QString settingsLocation() const;

public slots:
    Q_INVOKABLE void completeSetup();
    Q_INVOKABLE void resetSetup();

signals:
    void setupCompletedChanged();

private:
    bool m_setupCompleted = false;
};
