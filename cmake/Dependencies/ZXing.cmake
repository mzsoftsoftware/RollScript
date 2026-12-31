# -----------------------------------------------------------------------------
# ZXing-C++
# -----------------------------------------------------------------------------

include_guard(GLOBAL)

include(FetchContent)

# -----------------------------------------------------------------------------
# Build configuration
# -----------------------------------------------------------------------------

set(BUILD_SHARED_LIBS OFF)

set(ZXING_READERS OFF CACHE BOOL "" FORCE)
set(ZXING_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(ZXING_EXAMPLES OFF CACHE BOOL "" FORCE)
set(ZXING_EXAMPLES_QT OFF CACHE BOOL "" FORCE)
set(ZXING_USE_OPENCV OFF CACHE BOOL "" FORCE)
set(ZXING_C_API OFF CACHE BOOL "" FORCE)

# -----------------------------------------------------------------------------
# FetchContent
# -----------------------------------------------------------------------------

FetchContent_Declare(
    zxing
    GIT_REPOSITORY https://github.com/zxing-cpp/zxing-cpp.git
    GIT_TAG v3.0.2
)

FetchContent_MakeAvailable(zxing)

if(NOT TARGET ZXing)
    message(FATAL_ERROR
        "Could not find ZXing target"
    )
endif()

get_target_property(
    ZXING_TARGET_TYPE
    ZXing
    TYPE
)

if(NOT ZXING_TARGET_TYPE STREQUAL "STATIC_LIBRARY")
    message(FATAL_ERROR
        "ZXing must be built as a static library. "
        "Actual target type: ${ZXING_TARGET_TYPE}"
    )
endif()

# Static ZXing is linked into shared RollScript plugins.
set_target_properties(
    ZXing
    PROPERTIES
        POSITION_INDEPENDENT_CODE ON
)

# -----------------------------------------------------------------------------
# Compiler options
# -----------------------------------------------------------------------------

if(CMAKE_C_COMPILER_ID STREQUAL "GNU")
    target_compile_options(
        ZXing
        PRIVATE
            $<$<COMPILE_LANGUAGE:C>:-Wno-error=discarded-qualifiers>
    )
endif()

# -----------------------------------------------------------------------------
# Qt dependencies
# -----------------------------------------------------------------------------

target_link_libraries(
    ZXing
    PUBLIC
        Qt6::Core
        Qt6::Gui
)
