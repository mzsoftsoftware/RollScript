# -----------------------------------------------------------------------------
# RollScript project metadata and common settings
# -----------------------------------------------------------------------------

set(ROLLSCRIPT_PRODUCT_VERSION "0.1.1")
set(ROLLSCRIPT_RELEASE_DATE "2026-12-30")

# -----------------------------------------------------------------------------
# CMake modules
# -----------------------------------------------------------------------------

include(GNUInstallDirs)
include(FetchContent)

include("${CMAKE_SOURCE_DIR}/tools/License.cmake")

# -----------------------------------------------------------------------------
# Common build settings
# -----------------------------------------------------------------------------

set(CMAKE_COMPILE_WARNING_AS_ERROR ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

# Static third-party libraries may be linked into shared RollScript libraries.
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

add_compile_definitions(
    QT_NO_CAST_FROM_ASCII
    QT_NO_CAST_TO_ASCII
)
