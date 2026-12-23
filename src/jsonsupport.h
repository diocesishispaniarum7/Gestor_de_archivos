#pragma once

#include <QJsonDocument>
#include <QJsonObject>
#include <QString>
#include <QUrl>

/* Utilidades comunes para leer y escribir documentos JSON en disco. */
namespace JsonSupport {

bool readDocument(const QString &path, QJsonDocument *document, QString *error);
bool writeObject(const QString &path, const QJsonObject &object, QString *error);

/* Convierte una URL de QML en una ruta local; si ya es una ruta, la devuelve. */
QString localPath(const QUrl &url);

} // namespace JsonSupport
