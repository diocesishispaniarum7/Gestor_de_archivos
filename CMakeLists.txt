cmake_minimum_required(VERSION 3.21)

project(Gestor_de_archivos VERSION 1.0.0 LANGUAGES CXX)

include(GNUInstallDirs)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 QuickDialogs2 Gui)

qt_standard_project_setup(REQUIRES 6.5)

# Genera los archivos qmldir de los subdirectorios que contienen componentes QML.
qt_policy(SET QTP0004 NEW)

# Contenido de un diseño descargado de Figma a Qt, si existe.
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

file(GLOB APP_ICONS CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_LIST_DIR}/assets/icons/*.png"
)

# Icono propio del gestor: se usa en la ventana, en el ejecutable y en el escritorio.
set(APP_ICON_SOURCE "assets/app/gestor-de-archivos.png")
set(APP_ICON_NAME "gestor-de-archivos")
set(APP_ICON_SIZES 16 22 24 32 48 64 128 256 512)
set_source_files_properties(${APP_ICON_SOURCE} PROPERTIES
    QT_RESOURCE_ALIAS "${APP_ICON_NAME}.png"
)

set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_executable(appGestor_de_archivos
    main.cpp
    src/agendamanager.cpp
    src/agendamanager.h
    src/agendamodel.cpp
    src/agendamodel.h
    src/apppaths.cpp
    src/apppaths.h
    src/appsettings.cpp
    src/appsettings.h
    src/bookmarkmodel.cpp
    src/bookmarkmodel.h
    src/bookmarksmanager.cpp
    src/bookmarksmanager.h
    src/jsonsupport.cpp
    src/jsonsupport.h
    src/officemodel.cpp
    src/officemodel.h
)

target_compile_definitions(appGestor_de_archivos PRIVATE
    GESTOR_VERSION="${PROJECT_VERSION}"
)

qt_add_resources(appGestor_de_archivos "app_icon"
    PREFIX "/icons"
    FILES ${APP_ICON_SOURCE}
)

if(WIN32)
    enable_language(RC)
    # Se usan barras normales y el archivo .rc entrecomilla la ruta: así
    # funciona tanto con rutas de Windows (C:/...) como al compilar en Linux
    # con MinGW aunque la carpeta del proyecto contenga espacios.
    set(APP_ICON_RC_PATH "${CMAKE_CURRENT_SOURCE_DIR}/assets/app/${APP_ICON_NAME}.ico")
    configure_file("${CMAKE_CURRENT_SOURCE_DIR}/assets/app/app.rc.in"
                   "${CMAKE_CURRENT_BINARY_DIR}/${APP_ICON_NAME}.rc" @ONLY)
    target_sources(appGestor_de_archivos PRIVATE
                   "${CMAKE_CURRENT_BINARY_DIR}/${APP_ICON_NAME}.rc")
endif()

if(APPLE)
    set(MACOSX_BUNDLE_ICON_FILE "${APP_ICON_NAME}.icns")
    set(APP_ICON_MACOS "${CMAKE_CURRENT_SOURCE_DIR}/assets/app/${APP_ICON_NAME}.icns")
    set_source_files_properties(${APP_ICON_MACOS} PROPERTIES
        MACOSX_PACKAGE_LOCATION "Resources")
    target_sources(appGestor_de_archivos PRIVATE ${APP_ICON_MACOS})
endif()

qt_add_qml_module(appGestor_de_archivos
    URI Gestor_de_archivos
    VERSION 1.0
    QML_FILES
        Main.qml
        qml/Theme.qml
        qml/AboutDialog.qml
        qml/AgendaDialog.qml
        qml/AgendaSettingsDialog.qml
        qml/AppButton.qml
        qml/AppTextField.qml
        qml/BookmarkEditor.qml
        qml/BookmarksSettingsDialog.qml
        qml/CloseButton.qml
        qml/ContactEditor.qml
        qml/DialogFrame.qml
        qml/EditBoardDialog.qml
        qml/GeneralSettingsDialog.qml
        qml/InstructionBlock.qml
        qml/InstructionsDialog.qml
        qml/LinkLabel.qml
        qml/MenuButton.qml
        qml/MiniButton.qml
        qml/OfficeSettingsDialog.qml
        qml/OficinaView.qml
        qml/SettingsDialog.qml
        qml/SettingsPageDialog.qml
        qml/WelcomeDialog.qml
    RESOURCES
        ${APP_ICONS}
        assets/defaults/marcadores.json
)

set_target_properties(appGestor_de_archivos PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appGestor_de_archivos
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appGestor_de_archivos
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickDialogs2
        Qt6::Gui
)

install(TARGETS appGestor_de_archivos
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(UNIX AND NOT APPLE)
    install(FILES "assets/app/${APP_ICON_NAME}.desktop"
            DESTINATION "${CMAKE_INSTALL_DATADIR}/applications")
    foreach(icon_size IN LISTS APP_ICON_SIZES)
        install(FILES
                "assets/app/icons/hicolor/${icon_size}x${icon_size}/apps/${APP_ICON_NAME}.png"
                DESTINATION
                "${CMAKE_INSTALL_DATADIR}/icons/hicolor/${icon_size}x${icon_size}/apps")
    endforeach()
endif()
