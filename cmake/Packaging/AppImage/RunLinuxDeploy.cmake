
foreach(REQUIRED_VARIABLE LINUXDEPLOY LINUXDEPLOY_QT_PLUGIN QMAKE APPDIR SOURCE_DIR)

    if(NOT DEFINED ${REQUIRED_VARIABLE} OR "${${REQUIRED_VARIABLE}}" STREQUAL "")
        message(FATAL_ERROR "${REQUIRED_VARIABLE} is not defined")
    endif()

endforeach()

set(ROLLSCRIPT_ICON "${SOURCE_DIR}/Application/Resources/RollScript.svg")
set(ROLLSCRIPT_ICON_PNG "${APPDIR}/RollScript.png")
set(ROLLSCRIPT_DIRICON "${APPDIR}/.DirIcon")

if(NOT EXISTS "${ROLLSCRIPT_ICON}")
    message(FATAL_ERROR
        "RollScript SVG icon not found: ${ROLLSCRIPT_ICON}"
    )
endif()

find_program(RSVG_CONVERT_EXECUTABLE rsvg-convert)

if(NOT RSVG_CONVERT_EXECUTABLE)
    message(FATAL_ERROR
        "rsvg-convert not found. Please install the librsvg package."
    )
endif()

file(REMOVE
    "${ROLLSCRIPT_ICON_PNG}"
    "${ROLLSCRIPT_DIRICON}"
)

execute_process(
    COMMAND "${RSVG_CONVERT_EXECUTABLE}"
        --width 256
        --height 256
        --output "${ROLLSCRIPT_ICON_PNG}"
        "${ROLLSCRIPT_ICON}"
    RESULT_VARIABLE ICON_CONVERT_RESULT
)

if(NOT ICON_CONVERT_RESULT EQUAL 0 OR NOT EXISTS "${ROLLSCRIPT_ICON_PNG}")
    message(FATAL_ERROR
        "Failed to convert RollScript SVG icon to PNG"
    )
endif()

file(CREATE_LINK
    "RollScript.png"
    "${ROLLSCRIPT_DIRICON}"
    SYMBOLIC
    RESULT DIRICON_RESULT
)

if(DIRICON_RESULT)
    message(FATAL_ERROR
        "Failed to create AppDir .DirIcon: ${DIRICON_RESULT}"
    )
endif()

execute_process(
    COMMAND "${QMAKE}" -query QT_INSTALL_LIBS
    OUTPUT_VARIABLE QT_INSTALL_LIBS
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE QMAKE_RESULT
)

if(NOT QMAKE_RESULT EQUAL 0)
    message(FATAL_ERROR
        "Failed to query QT_INSTALL_LIBS from QMAKE"
    )
endif()

get_filename_component(
    DEPLOY_TOOLS_DIR
    "${LINUXDEPLOY_QT_PLUGIN}"
    DIRECTORY
)

execute_process(
    COMMAND "${CMAKE_COMMAND}" -E env
        "PATH=${DEPLOY_TOOLS_DIR}:$ENV{PATH}"
        "QMAKE=${QMAKE}"
        "NO_STRIP=1"
        "EXTRA_PLATFORM_PLUGINS=libqwayland.so"
        "LD_LIBRARY_PATH=${QT_INSTALL_LIBS}:$ENV{LD_LIBRARY_PATH}"
        "AS_VALIDATE_NONET=1"
        "${LINUXDEPLOY}" --verbosity=0 --appdir "${APPDIR}" --plugin qt --output appimage
    WORKING_DIRECTORY "${APPDIR}/.."
    RESULT_VARIABLE DEPLOY_RESULT
)

if(NOT DEPLOY_RESULT EQUAL 0)
    message(FATAL_ERROR
        "linuxdeploy failed with exit code ${DEPLOY_RESULT}"
    )
endif()

