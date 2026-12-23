#pragma once

#include <QString>

/* Rutas de datos compartidas por los distintos gestores de la aplicación.
 *
 * Modo normal: los datos viven en la carpeta de datos del usuario y la
 * configuración en un archivo config.ini (no se usa el registro de Windows).
 *
 * Modo portable: si existe un archivo portable.txt junto al ejecutable (o se
 * inicia con --portable), todo se guarda en la carpeta datos/ junto al .exe.
 */
namespace AppPaths {

QString applicationDirectory();
QString standardDataDirectory();
QString portableDataDirectory();

bool isPortableRequested();
bool isPortableActive();

QString dataDirectory();
QString configFile();
QString bookmarksFile();
QString agendaFile();

/* Prepara la carpeta de datos, migra la configuración antigua y, si se cambia
 * de modo normal <-> portable, copia los datos que falten. */
void initialize();

} // namespace AppPaths
