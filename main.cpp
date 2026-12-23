#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include "src/agendamanager.h"
#include "src/apppaths.h"
#include "src/appsettings.h"
#include "src/bookmarksmanager.h"
#include "src/officemodel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QCoreApplication::setApplicationName(QStringLiteral("Gestor de archivos"));
    QGuiApplication::setApplicationDisplayName(QStringLiteral("Gestor de Archivos"));
#ifdef GESTOR_VERSION
    QGuiApplication::setApplicationVersion(QStringLiteral(GESTOR_VERSION));
#else
    QGuiApplication::setApplicationVersion(QStringLiteral("1.0.0"));
#endif

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    // Prepara config.ini y migra los ajustes antiguos antes de crear los
    // gestores, que ya leen su configuración al construirse.
    AppPaths::initialize();

    // Icono de la aplicación: ventana, barra de tareas y asociación de escritorio.
#if defined(Q_OS_UNIX) && !defined(Q_OS_MACOS)
    QGuiApplication::setDesktopFileName(QStringLiteral("gestor-de-archivos"));
#endif
    QIcon appIcon = QIcon::fromTheme(QStringLiteral("gestor-de-archivos"));
    if (appIcon.isNull())
        appIcon = QIcon(QStringLiteral(":/icons/gestor-de-archivos.png"));
    QGuiApplication::setWindowIcon(appIcon);

    BookmarksManager bookmarks;
    AgendaManager agenda;
    OfficeModel office;
    AppSettings appSettings;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("gestor"), &bookmarks);
    engine.rootContext()->setContextProperty(QStringLiteral("agenda"), &agenda);
    engine.rootContext()->setContextProperty(QStringLiteral("office"), &office);
    engine.rootContext()->setContextProperty(QStringLiteral("appInfo"), &appSettings);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("Gestor_de_archivos", "Main");

    return QGuiApplication::exec();
}
