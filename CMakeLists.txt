cmake_minimum_required(VERSION 3.24)

include("${CMAKE_SOURCE_DIR}/cmake/Project.cmake")

project(RollScript
    VERSION ${ROLLSCRIPT_PRODUCT_VERSION}
    LANGUAGES C CXX
)

include("${CMAKE_SOURCE_DIR}/cmake/PluginRegistry.cmake")

# -----------------------------------------------------------------------------
# Qt
# -----------------------------------------------------------------------------

set(QT_ENABLE_VERBOSE_DEPLOYMENT ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core
    Widgets
    Gui
    Svg
    LinguistTools
)

qt_standard_project_setup()

# -----------------------------------------------------------------------------
# Tools
# -----------------------------------------------------------------------------

set(TOOLS_FILES
    ${CMAKE_SOURCE_DIR}/tools/License.cmake
    ${CMAKE_SOURCE_DIR}/tools/update-license-metadata.sh
)

add_custom_target(Tools
    SOURCES ${TOOLS_FILES}
)

set_target_properties(Tools PROPERTIES
    FOLDER "Tools"
)

# -----------------------------------------------------------------------------
# Components
# -----------------------------------------------------------------------------

add_subdirectory(Core)
add_subdirectory(Application)
add_subdirectory(Plugins)

# -----------------------------------------------------------------------------
# Plugin registry
# -----------------------------------------------------------------------------

rollscript_get_registered_plugins(ROLLSCRIPT_PLUGIN_TARGETS)

# -----------------------------------------------------------------------------
# Runtime layout
# -----------------------------------------------------------------------------

set(ROLLSCRIPT_RUNTIME_DIR ${CMAKE_INSTALL_BINDIR})

# -----------------------------------------------------------------------------
# Application
# -----------------------------------------------------------------------------

install(TARGETS RollScript
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

# -----------------------------------------------------------------------------
# Core
# -----------------------------------------------------------------------------

install(TARGETS RollScriptCore
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

# -----------------------------------------------------------------------------
# Plugins
# -----------------------------------------------------------------------------

foreach(PLUGIN_TARGET IN LISTS ROLLSCRIPT_PLUGIN_TARGETS)

    get_target_property(
        PLUGIN_INSTALL_DESTINATION
        "${PLUGIN_TARGET}"
        ROLLSCRIPT_PLUGIN_INSTALL_DESTINATION
    )

    if(NOT PLUGIN_INSTALL_DESTINATION)
        message(FATAL_ERROR
            "Plugin has no install destination: ${PLUGIN_TARGET}"
        )
    endif()

    install(TARGETS "${PLUGIN_TARGET}"
        RUNTIME DESTINATION "${PLUGIN_INSTALL_DESTINATION}"
        LIBRARY DESTINATION "${PLUGIN_INSTALL_DESTINATION}"
    )

endforeach()

# -----------------------------------------------------------------------------
# Runtime paths and Linux desktop integration
# -----------------------------------------------------------------------------

if(UNIX AND NOT APPLE)

    set_target_properties(RollScript PROPERTIES
        INSTALL_RPATH "$ORIGIN/../lib"
    )

    set_target_properties(RollScriptCore PROPERTIES
        INSTALL_RPATH "$ORIGIN"
    )

    foreach(PLUGIN_TARGET IN LISTS ROLLSCRIPT_PLUGIN_TARGETS)

        set_target_properties("${PLUGIN_TARGET}" PROPERTIES
            INSTALL_RPATH "$ORIGIN/../../lib"
        )

    endforeach()

    install(FILES
        ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.desktop
        DESTINATION share/applications
    )

    install(FILES
        ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.appdata.xml
        DESTINATION share/metainfo
    )

    install(FILES
        ${CMAKE_SOURCE_DIR}/Application/Resources/RollScript.svg
        DESTINATION share/icons/hicolor/scalable/apps
    )

endif()

# -----------------------------------------------------------------------------
# Linux AppImage
# -----------------------------------------------------------------------------

if(UNIX AND NOT APPLE)

    set(LINUXDEPLOY_EXECUTABLE
        ${CMAKE_BINARY_DIR}/linuxdeploy-x86_64.AppImage
    )

    set(LINUXDEPLOY_QT_PLUGIN
        ${CMAKE_BINARY_DIR}/linuxdeploy-plugin-qt
    )

    add_custom_command(
        OUTPUT ${LINUXDEPLOY_EXECUTABLE}

        COMMAND ${CMAKE_COMMAND}
            -DURL=https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
            -DOUTPUT=${LINUXDEPLOY_EXECUTABLE}
            -P ${CMAKE_SOURCE_DIR}/packaging/DownloadFile.cmake

        COMMENT "Downloading linuxdeploy"

        VERBATIM
    )

    add_custom_command(
        OUTPUT ${LINUXDEPLOY_QT_PLUGIN}

        COMMAND ${CMAKE_COMMAND}
            -DURL=https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage
            -DOUTPUT=${LINUXDEPLOY_QT_PLUGIN}
            -P ${CMAKE_SOURCE_DIR}/packaging/DownloadFile.cmake

        COMMENT "Downloading linuxdeploy Qt plugin"

        VERBATIM
    )

    add_custom_target(AppDir

        COMMAND ${CMAKE_COMMAND} -E rm -rf
            ${CMAKE_BINARY_DIR}/AppDir

        COMMAND ${CMAKE_COMMAND} -E env
            DESTDIR=${CMAKE_BINARY_DIR}/AppDir
            ${CMAKE_COMMAND} --install
                ${CMAKE_BINARY_DIR}
                --prefix /
                --config $<CONFIG>

        DEPENDS
            RollScript
            RollScriptCore
            ${ROLLSCRIPT_PLUGIN_TARGETS}

        COMMENT "Creating RollScript AppDir"

        SOURCES
            ${CMAKE_SOURCE_DIR}/packaging/DownloadFile.cmake
            ${CMAKE_SOURCE_DIR}/packaging/RunLinuxDeploy.cmake
            ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.desktop
            ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.appdata.xml
    )

    set_target_properties(AppDir PROPERTIES
        FOLDER "Packaging"
    )

    find_program(QMAKE_EXECUTABLE
        NAMES qmake6 qmake
        HINTS "${CMAKE_PREFIX_PATH}/bin"
        REQUIRED
    )

    add_custom_target(AppImage

        COMMAND ${CMAKE_COMMAND}
            -DLINUXDEPLOY=${LINUXDEPLOY_EXECUTABLE}
            -DLINUXDEPLOY_QT_PLUGIN=${LINUXDEPLOY_QT_PLUGIN}
            -DQMAKE=${QMAKE_EXECUTABLE}
            -DAPPDIR=${CMAKE_BINARY_DIR}/AppDir
            -P ${CMAKE_SOURCE_DIR}/packaging/RunLinuxDeploy.cmake

        DEPENDS
            AppDir
            ${LINUXDEPLOY_EXECUTABLE}
            ${LINUXDEPLOY_QT_PLUGIN}

        COMMENT "Creating RollScript AppImage"
    )

    set_target_properties(AppImage PROPERTIES
        FOLDER "Packaging"
    )

    add_custom_target(RollScript_AppImage)

    add_dependencies(RollScript_AppImage
        AppImage
    )

    set_target_properties(RollScript_AppImage PROPERTIES
        FOLDER "Packaging"
    )

endif()

# -----------------------------------------------------------------------------
# Qt Installer Framework - offline installer on Linux and Windows
# -----------------------------------------------------------------------------

set(QTIFW_ROOT "" CACHE PATH
    "Qt Installer Framework installation root"
)

set(QTIFW_SEARCH_PATHS)

# Explicit CMake setting
if(QTIFW_ROOT)
    list(APPEND QTIFW_SEARCH_PATHS
        "${QTIFW_ROOT}/bin"
    )
endif()

# Environment variable
if(DEFINED ENV{QTIFW_ROOT}
    AND NOT "$ENV{QTIFW_ROOT}" STREQUAL ""
)
    list(APPEND QTIFW_SEARCH_PATHS
        "$ENV{QTIFW_ROOT}/bin"
    )
endif()

# Search Qt Installer Framework alongside the Qt installation.
if(DEFINED ENV{HOME}
    AND NOT "$ENV{HOME}" STREQUAL ""
)

    file(GLOB QTIFW_HOME_PATHS
        LIST_DIRECTORIES TRUE
        "$ENV{HOME}/Qt/*/Tools/QtInstallerFramework/*/bin"
    )

    list(APPEND QTIFW_SEARCH_PATHS
        ${QTIFW_HOME_PATHS}
    )

endif()

# Also search relative to the active Qt installation.
if(DEFINED Qt6_DIR)

    get_filename_component(
        QT6_PACKAGE_DIR
        "${Qt6_DIR}"
        ABSOLUTE
    )

    get_filename_component(
        QT6_CMAKE_DIR
        "${QT6_PACKAGE_DIR}"
        DIRECTORY
    )

    get_filename_component(
        QT6_LIB_DIR
        "${QT6_CMAKE_DIR}"
        DIRECTORY
    )

    get_filename_component(
        QT6_KIT_DIR
        "${QT6_LIB_DIR}"
        DIRECTORY
    )

    file(GLOB QTIFW_QT_PATHS
        LIST_DIRECTORIES TRUE
        "${QT6_KIT_DIR}/Tools/QtInstallerFramework/*/bin"
        "${QT6_KIT_DIR}/../Tools/QtInstallerFramework/*/bin"
    )

    list(APPEND QTIFW_SEARCH_PATHS
        ${QTIFW_QT_PATHS}
    )

endif()

find_program(BINARYCREATOR_EXECUTABLE
    NAMES binarycreator binarycreator.exe
    HINTS ${QTIFW_SEARCH_PATHS}
)

if(NOT BINARYCREATOR_EXECUTABLE)

    message(FATAL_ERROR
        "Qt Installer Framework binarycreator was not found. "
        "Searched QTIFW_ROOT, the Qt installation and ~/Qt. "
        "Set QTIFW_ROOT to the Qt Installer Framework installation root."
    )

endif()

message(STATUS
    "Qt Installer Framework: ${BINARYCREATOR_EXECUTABLE}"
)

# -----------------------------------------------------------------------------
# Qt IFW configuration
# -----------------------------------------------------------------------------

configure_file(
    ${CMAKE_SOURCE_DIR}/packaging/ifw/config/config.xml.in
    ${CMAKE_BINARY_DIR}/ifw/config/config.xml
    @ONLY
)

configure_file(
    ${CMAKE_SOURCE_DIR}/packaging/ifw/packages/com.mzsoft.rollscript/meta/package.xml.in
    ${CMAKE_BINARY_DIR}/ifw/packages/com.mzsoft.rollscript/meta/package.xml
    @ONLY
)

# -----------------------------------------------------------------------------
# Offline installer
# -----------------------------------------------------------------------------

add_custom_target(OfflineInstaller

    COMMAND ${CMAKE_COMMAND}
        -DBUILD_DIR=${CMAKE_BINARY_DIR}
        -DSOURCE_DIR=${CMAKE_SOURCE_DIR}
        -DBINARYCREATOR=${BINARYCREATOR_EXECUTABLE}
        -DIFW_CONFIG_DIR=${CMAKE_BINARY_DIR}/ifw/config
        -DIFW_PACKAGE_DIR=${CMAKE_BINARY_DIR}/ifw/packages
        -DPROJECT_VERSION=${ROLLSCRIPT_PRODUCT_VERSION}
        -DPLATFORM=${CMAKE_SYSTEM_NAME}
        -P ${CMAKE_SOURCE_DIR}/cmake/CreateOfflineInstaller.cmake

    DEPENDS
        RollScript
        RollScriptCore
        ${ROLLSCRIPT_PLUGIN_TARGETS}

    COMMENT "Creating RollScript Qt IFW offline installer"

    VERBATIM
)

set_target_properties(OfflineInstaller PROPERTIES
    FOLDER "Packaging"
)

if(UNIX AND NOT APPLE)

    add_custom_target(RollScript_Linux_Installer)

    add_dependencies(RollScript_Linux_Installer
        OfflineInstaller
    )

    set_target_properties(RollScript_Linux_Installer PROPERTIES
        FOLDER "Packaging"
    )

elseif(WIN32)

    add_custom_target(RollScript_Windows_Installer)

    add_dependencies(RollScript_Windows_Installer
        OfflineInstaller
    )

    set_target_properties(RollScript_Windows_Installer PROPERTIES
        FOLDER "Packaging"
    )

endif()
