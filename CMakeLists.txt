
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
# Packaging
# -----------------------------------------------------------------------------

include("${CMAKE_SOURCE_DIR}/cmake/Packaging/Packaging.cmake")

