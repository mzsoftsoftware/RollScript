
# -----------------------------------------------------------------------------
# Linux AppImage packaging
# -----------------------------------------------------------------------------

set(LINUXDEPLOY_EXECUTABLE
    ${CMAKE_BINARY_DIR}/linuxdeploy-x86_64.AppImage
)

set(LINUXDEPLOY_QT_PLUGIN
    ${CMAKE_BINARY_DIR}/linuxdeploy-plugin-qt
)

# -----------------------------------------------------------------------------
# Determine the active Qt installation
# -----------------------------------------------------------------------------

if(NOT DEFINED Qt6_DIR OR "${Qt6_DIR}" STREQUAL "")

    message(FATAL_ERROR
        "Qt6_DIR is not defined. Cannot determine the active Qt installation."
    )

endif()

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

find_program(ROLLSCRIPT_QMAKE_EXECUTABLE
    NAMES qmake6 qmake
    HINTS "${QT6_KIT_DIR}/bin"
    NO_DEFAULT_PATH
    NO_CACHE
    REQUIRED
)

execute_process(
    COMMAND "${ROLLSCRIPT_QMAKE_EXECUTABLE}" -query QT_VERSION
    OUTPUT_VARIABLE ROLLSCRIPT_QMAKE_QT_VERSION
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE QMAKE_VERSION_RESULT
)

if(NOT QMAKE_VERSION_RESULT EQUAL 0)
    message(FATAL_ERROR
        "Could not determine Qt version using ${ROLLSCRIPT_QMAKE_EXECUTABLE}"
    )
endif()

message(STATUS "AppImage qmake: ${ROLLSCRIPT_QMAKE_EXECUTABLE}")
message(STATUS "AppImage Qt version: ${ROLLSCRIPT_QMAKE_QT_VERSION}")

if(NOT ROLLSCRIPT_QMAKE_QT_VERSION VERSION_EQUAL Qt6_VERSION)
    message(FATAL_ERROR
        "Qt version mismatch: CMake uses Qt ${Qt6_VERSION}, "
        "but qmake reports Qt ${ROLLSCRIPT_QMAKE_QT_VERSION}."
    )
endif()

# -----------------------------------------------------------------------------
# Download linuxdeploy
# -----------------------------------------------------------------------------

add_custom_command(
    OUTPUT ${LINUXDEPLOY_EXECUTABLE}

    COMMAND ${CMAKE_COMMAND}
        -DURL=https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
        -DOUTPUT=${LINUXDEPLOY_EXECUTABLE}
        -P ${CMAKE_CURRENT_LIST_DIR}/DownloadFile.cmake

    COMMENT "Downloading linuxdeploy"

    VERBATIM
)

# -----------------------------------------------------------------------------
# Download linuxdeploy Qt plugin
# -----------------------------------------------------------------------------

add_custom_command(
    OUTPUT ${LINUXDEPLOY_QT_PLUGIN}

    COMMAND ${CMAKE_COMMAND}
        -DURL=https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage
        -DOUTPUT=${LINUXDEPLOY_QT_PLUGIN}
        -P ${CMAKE_CURRENT_LIST_DIR}/DownloadFile.cmake

    COMMENT "Downloading linuxdeploy Qt plugin"

    VERBATIM
)

# -----------------------------------------------------------------------------
# AppDir
# -----------------------------------------------------------------------------

add_custom_target(AppDir

    COMMAND ${CMAKE_COMMAND} -E rm -rf
        ${CMAKE_BINARY_DIR}/AppDir

    COMMAND ${CMAKE_COMMAND} -E env
        DESTDIR=${CMAKE_BINARY_DIR}/AppDir
        ${CMAKE_COMMAND} --install
            ${CMAKE_BINARY_DIR}
            --prefix /usr
            --config $<CONFIG>

    DEPENDS
        RollScript
        RollScriptCore
        ${ROLLSCRIPT_PLUGIN_TARGETS}

    COMMENT "Creating RollScript AppDir"

    SOURCES
        ${CMAKE_CURRENT_LIST_DIR}/DownloadFile.cmake
        ${CMAKE_CURRENT_LIST_DIR}/RunLinuxDeploy.cmake
        ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.desktop
        ${CMAKE_SOURCE_DIR}/packaging/de.mzsoft.RollScript.appdata.xml
)

set_target_properties(AppDir PROPERTIES
    FOLDER "Packaging"
)

# -----------------------------------------------------------------------------
# AppImage
# -----------------------------------------------------------------------------

add_custom_target(AppImage

    COMMAND ${CMAKE_COMMAND}
        -DLINUXDEPLOY=${LINUXDEPLOY_EXECUTABLE}
        -DLINUXDEPLOY_QT_PLUGIN=${LINUXDEPLOY_QT_PLUGIN}
        -DQMAKE=${ROLLSCRIPT_QMAKE_EXECUTABLE}
        -DAPPDIR=${CMAKE_BINARY_DIR}/AppDir
        -DSOURCE_DIR=${CMAKE_SOURCE_DIR}
        -P ${CMAKE_CURRENT_LIST_DIR}/RunLinuxDeploy.cmake

    DEPENDS
        AppDir
        ${LINUXDEPLOY_EXECUTABLE}
        ${LINUXDEPLOY_QT_PLUGIN}

    COMMENT "Creating RollScript AppImage"
)

set_target_properties(AppImage PROPERTIES
    FOLDER "Packaging"
)

# -----------------------------------------------------------------------------
# Public AppImage target
# -----------------------------------------------------------------------------

add_custom_target(RollScript_AppImage)

add_dependencies(RollScript_AppImage
    AppImage
)

set_target_properties(RollScript_AppImage PROPERTIES
    FOLDER "Packaging"
)

