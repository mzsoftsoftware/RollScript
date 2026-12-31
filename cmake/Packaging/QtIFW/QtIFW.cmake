
# -----------------------------------------------------------------------------
# Qt Installer Framework - offline installer on Linux and Windows
# -----------------------------------------------------------------------------

set(QTIFW_ROOT "" CACHE PATH
    "Qt Installer Framework installation root"
)

set(QTIFW_SEARCH_PATHS)

# -----------------------------------------------------------------------------
# Explicit CMake setting
# -----------------------------------------------------------------------------

if(QTIFW_ROOT)

    list(APPEND QTIFW_SEARCH_PATHS
        "${QTIFW_ROOT}/bin"
    )

endif()

# -----------------------------------------------------------------------------
# Environment variable
# -----------------------------------------------------------------------------

if(DEFINED ENV{QTIFW_ROOT}
    AND NOT "$ENV{QTIFW_ROOT}" STREQUAL ""
)

    list(APPEND QTIFW_SEARCH_PATHS
        "$ENV{QTIFW_ROOT}/bin"
    )

endif()

# -----------------------------------------------------------------------------
# Search Qt Installer Framework alongside the Qt installation
# -----------------------------------------------------------------------------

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

# -----------------------------------------------------------------------------
# Search relative to the active Qt installation
# -----------------------------------------------------------------------------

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

# -----------------------------------------------------------------------------
# Find binarycreator
# -----------------------------------------------------------------------------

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
        -P ${CMAKE_CURRENT_LIST_DIR}/CreateOfflineInstaller.cmake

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

# -----------------------------------------------------------------------------
# Platform-specific installer targets
# -----------------------------------------------------------------------------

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

