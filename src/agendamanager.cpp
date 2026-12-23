#include "agendamanager.h"

#include "apppaths.h"
#include "jsonsupport.h"

#include <QDate>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QUrl>
#include <QUuid>

namespace {

QString readText(const QJsonObject &object, const QStringList &keys)
{
    for (const QString &key : keys) {
        const QJsonValue value = object.value(key);
        if (value.isString()) {
            const QString text = value.toString().trimmed();
            if (!text.isEmpty())
                return text;
        }
    }
    return {};
}

AgendaEntry entryFromJson(const QJsonObject &object)
{
    AgendaEntry entry;
    entry.id = readText(object, {QStringLiteral("id"), QStringLiteral("uuid")});
    entry.company = readText(object,
                             {QStringLiteral("empresa"), QStringLiteral("company"),
                              QStringLiteral("nombre"), QStringLiteral("name")});
    entry.person = readText(object,
                            {QStringLiteral("persona"), QStringLiteral("person"),
                             QStringLiteral("contacto"), QStringLiteral("contact")});
    entry.phone = readText(object,
                           {QStringLiteral("telefono"), QStringLiteral("phone"),
                            QStringLiteral("movil"), QStringLiteral("mobile")});
    entry.phone2 = readText(object,
                            {QStringLiteral("telefono2"), QStringLiteral("phone2"),
                             QStringLiteral("movil2")});
    entry.email = readText(object,
                           {QStringLiteral("email"), QStringLiteral("correo"),
                            QStringLiteral("mail")});

    if (entry.id.isEmpty())
        entry.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    return entry;
}

bool isEmptyContact(const AgendaEntry &entry)
{
    return entry.company.isEmpty() && entry.person.isEmpty() && entry.phone.isEmpty()
        && entry.phone2.isEmpty() && entry.email.isEmpty();
}

struct ParsedAgenda
{
    QVector<AgendaEntry> contacts;
    bool found = false;
};

ParsedAgenda parseAgenda(const QJsonDocument &document)
{
    ParsedAgenda parsed;

    QJsonArray array;
    if (document.isArray()) {
        array = document.array();
        parsed.found = true;
    } else if (document.isObject()) {
        const QJsonObject root = document.object();
        const QJsonValue contactsValue = root.value(QStringLiteral("contacts"));
        const QJsonValue contactosValue = root.value(QStringLiteral("contactos"));
        const QJsonValue agendaValue = root.value(QStringLiteral("agenda"));

        if (contactsValue.isArray()) {
            array = contactsValue.toArray();
            parsed.found = true;
        } else if (contactosValue.isArray()) {
            array = contactosValue.toArray();
            parsed.found = true;
        } else if (agendaValue.isArray()) {
            array = agendaValue.toArray();
            parsed.found = true;
        }
    }

    for (const QJsonValue &value : array) {
        if (!value.isObject())
            continue;
        const AgendaEntry entry = entryFromJson(value.toObject());
        if (!isEmptyContact(entry))
            parsed.contacts.append(entry);
    }

    return parsed;
}

QJsonObject contactToJson(const AgendaEntry &entry)
{
    QJsonObject object;
    object.insert(QStringLiteral("id"), entry.id);
    object.insert(QStringLiteral("empresa"), entry.company);
    object.insert(QStringLiteral("persona"), entry.person);
    object.insert(QStringLiteral("telefono"), entry.phone);
    object.insert(QStringLiteral("telefono2"), entry.phone2);
    object.insert(QStringLiteral("email"), entry.email);
    return object;
}

QJsonArray contactsToJson(const QVector<AgendaEntry> &contacts)
{
    QJsonArray array;
    for (const AgendaEntry &entry : contacts)
        array.append(contactToJson(entry));
    return array;
}

QString localPath(const QUrl &url)
{
    return JsonSupport::localPath(url);
}

} // namespace

AgendaManager::AgendaManager(QObject *parent)
    : QObject(parent)
    , m_model(new AgendaModel(this))
{
    connect(m_model, &AgendaModel::countChanged, this, &AgendaManager::countChanged);
    connect(m_model, &AgendaModel::filterChanged, this, &AgendaManager::filterChanged);
    load();
}

QString AgendaManager::dataFilePath() const
{
    return AppPaths::agendaFile();
}

void AgendaManager::setFilter(const QString &filter)
{
    m_model->setFilter(filter);
}

void AgendaManager::load()
{
    const QString path = dataFilePath();
    if (!QFileInfo::exists(path))
        return;

    QJsonDocument document;
    QString errorText;
    if (!JsonSupport::readDocument(path, &document, &errorText)) {
        emit error(errorText);
        return;
    }

    const ParsedAgenda parsed = parseAgenda(document);
    if (!parsed.found) {
        emit error(tr("El archivo de la agenda no tiene un formato válido."));
        return;
    }

    m_model->setEntries(parsed.contacts);
}

void AgendaManager::save() const
{
    QJsonObject root;
    root.insert(QStringLiteral("app"), QStringLiteral("Gestor de Archivos"));
    root.insert(QStringLiteral("version"), 2);
    root.insert(QStringLiteral("contacts"), contactsToJson(m_model->entries()));

    QString errorText;
    if (!JsonSupport::writeObject(dataFilePath(), root, &errorText))
        emit const_cast<AgendaManager *>(this)->error(errorText);
}

QVariantMap AgendaManager::contact(int entryIndex) const
{
    const AgendaEntry entry = m_model->entryAt(entryIndex);
    QVariantMap result;
    result.insert(QStringLiteral("entryIndex"), entryIndex);
    result.insert(QStringLiteral("id"), entry.id);
    result.insert(QStringLiteral("company"), entry.company);
    result.insert(QStringLiteral("person"), entry.person);
    result.insert(QStringLiteral("phone"), entry.phone);
    result.insert(QStringLiteral("phone2"), entry.phone2);
    result.insert(QStringLiteral("email"), entry.email);
    return result;
}

QString AgendaManager::saveContact(int entryIndex,
                                   const QString &company,
                                   const QString &person,
                                   const QString &phone,
                                   const QString &phone2,
                                   const QString &email)
{
    AgendaEntry entry;
    const bool editing = entryIndex >= 0;
    if (editing) {
        if (entryIndex >= m_model->totalCount())
            return tr("El contacto seleccionado ya no existe.");
        entry = m_model->entryAt(entryIndex);
    }

    entry.company = company.trimmed();
    entry.person = person.trimmed();
    entry.phone = phone.trimmed();
    entry.phone2 = phone2.trimmed();
    entry.email = email.trimmed();

    if (entry.company.isEmpty() && entry.person.isEmpty())
        return tr("Indica al menos la empresa o la persona del contacto.");
    if (!entry.email.isEmpty() && !entry.email.contains(QLatin1Char('@')))
        return tr("El correo electrónico no parece válido.");
    if (entry.phone == entry.phone2)
        entry.phone2.clear();
    if (entry.phone.isEmpty() && !entry.phone2.isEmpty()) {
        entry.phone = entry.phone2;
        entry.phone2.clear();
    }
    if (entry.id.isEmpty())
        entry.id = QUuid::createUuid().toString(QUuid::WithoutBraces);

    if (editing)
        m_model->replaceEntry(entryIndex, entry);
    else
        m_model->append(entry);

    save();
    return {};
}

void AgendaManager::deleteContact(int entryIndex)
{
    if (entryIndex < 0 || entryIndex >= m_model->totalCount())
        return;

    m_model->removeEntry(entryIndex);
    save();
}

void AgendaManager::callContact(int entryIndex)
{
    const AgendaEntry entry = m_model->entryAt(entryIndex);
    QString number = entry.phone.isEmpty() ? entry.phone2 : entry.phone;
    number.remove(QRegularExpression(QStringLiteral("[^0-9+*#]")));
    if (number.isEmpty()) {
        emit error(tr("Este contacto no tiene un teléfono para llamar."));
        return;
    }

    if (!QDesktopServices::openUrl(QUrl(QStringLiteral("tel:") + number)))
        emit error(tr("No se pudo abrir la aplicación de teléfono."));
}

void AgendaManager::emailContact(int entryIndex)
{
    const AgendaEntry entry = m_model->entryAt(entryIndex);
    if (entry.email.isEmpty() || !entry.email.contains(QLatin1Char('@'))) {
        emit error(tr("Este contacto no tiene un correo electrónico válido."));
        return;
    }

    if (!QDesktopServices::openUrl(QUrl(QStringLiteral("mailto:") + entry.email)))
        emit error(tr("No se pudo abrir la aplicación de correo."));
}

void AgendaManager::toggleGroup(const QString &groupKey)
{
    m_model->toggleGroup(groupKey);
}

void AgendaManager::collapseAll()
{
    m_model->collapseAll();
}

void AgendaManager::expandAll()
{
    m_model->expandAll();
}

void AgendaManager::resetAll()
{
    m_model->setFilter(QString());
    m_model->setEntries({});

    const QString path = dataFilePath();
    if (QFileInfo::exists(path) && !QFile::remove(path))
        emit error(tr("No se pudo borrar el archivo de la agenda."));
}

void AgendaManager::exportTo(const QUrl &fileUrl)
{
    QString path = localPath(fileUrl);
    if (path.isEmpty()) {
        emit error(tr("No se seleccionó ningún archivo de destino."));
        return;
    }
    if (QFileInfo(path).suffix().isEmpty())
        path += QStringLiteral(".json");

    QJsonObject root;
    root.insert(QStringLiteral("app"), QStringLiteral("Gestor de Archivos"));
    root.insert(QStringLiteral("version"), 2);
    root.insert(QStringLiteral("exportedAt"),
                QDateTime::currentDateTimeUtc().toString(Qt::ISODate));
    root.insert(QStringLiteral("contacts"), contactsToJson(m_model->entries()));

    QString errorText;
    if (!JsonSupport::writeObject(path, root, &errorText)) {
        emit error(errorText);
        return;
    }

    emit info(tr("Agenda exportada en %1").arg(QDir::toNativeSeparators(path)));
}

void AgendaManager::importFrom(const QUrl &fileUrl)
{
    const QString path = localPath(fileUrl);
    if (path.isEmpty()) {
        emit error(tr("No se seleccionó ningún archivo para importar."));
        return;
    }

    QJsonDocument document;
    QString errorText;
    if (!JsonSupport::readDocument(path, &document, &errorText)) {
        emit error(errorText);
        return;
    }

    const ParsedAgenda parsed = parseAgenda(document);
    if (!parsed.found || parsed.contacts.isEmpty()) {
        emit error(tr("El archivo no contiene contactos válidos para la agenda."));
        return;
    }

    m_model->setFilter(QString());
    applyEntries(parsed.contacts);
    save();
    emit info(tr("Importados %1 contacto(s) en la agenda.").arg(parsed.contacts.size()));
}

QString AgendaManager::suggestedExportName() const
{
    return QStringLiteral("agenda-contactos-%1.json")
        .arg(QDate::currentDate().toString(QStringLiteral("yyyy-MM-dd")));
}

void AgendaManager::applyEntries(const QVector<AgendaEntry> &entries)
{
    m_model->setEntries(entries);
}
