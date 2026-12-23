#include "jsonsupport.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonParseError>
#include <QSaveFile>

namespace JsonSupport {

bool readDocument(const QString &path, QJsonDocument *document, QString *error)
{
    if (path.isEmpty()) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se seleccionó ningún archivo.");
        return false;
    }

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se pudo leer el archivo seleccionado.");
        return false;
    }

    QJsonParseError parseError;
    const QJsonDocument parsed = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "El archivo no es un JSON válido.");
        return false;
    }

    if (document)
        *document = parsed;
    return true;
}

bool writeObject(const QString &path, const QJsonObject &object, QString *error)
{
    if (path.isEmpty()) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se seleccionó ningún archivo de destino.");
        return false;
    }

    const QFileInfo info(path);
    if (!QDir().mkpath(info.absolutePath())) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se pudo crear la carpeta de destino.");
        return false;
    }

    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly)) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se pudo escribir el archivo de destino.");
        return false;
    }

    if (file.write(QJsonDocument(object).toJson(QJsonDocument::Indented)) < 0) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se pudo escribir el archivo de destino.");
        return false;
    }

    if (!file.commit()) {
        if (error)
            *error = QCoreApplication::translate("JsonSupport", "No se pudo guardar el archivo de destino.");
        return false;
    }

    return true;
}

QString localPath(const QUrl &url)
{
    const QString path = url.toLocalFile();
    return path.isEmpty() ? url.toString() : path;
}

} // namespace JsonSupport
