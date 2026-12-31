
foreach(REQUIRED_VARIABLE BUILD_DIR SOURCE_DIR BINARYCREATOR IFW_CONFIG_DIR IFW_PACKAGE_DIR PROJECT_VERSION PLATFORM)

    if(NOT DEFINED ${REQUIRED_VARIABLE} OR "${${REQUIRED_VARIABLE}}" STREQUAL "")
        message(FATAL_ERROR "${REQUIRED_VARIABLE} is not defined")
    endif()

endforeach()

if(NOT EXISTS "${BINARYCREATOR}")
    message(FATAL_ERROR
        "Qt Installer Framework binarycreator was not found. "
        "Install Qt IFW and set QTIFW_ROOT or add binarycreator to PATH."
    )
endif()

set(PACKAGE_ID com.mzsoft.rollscript)
set(PACKAGE_ROOT "${IFW_PACKAGE_DIR}/${PACKAGE_ID}")
set(PACKAGE_DATA "${PACKAGE_ROOT}/data")

file(REMOVE_RECURSE "${PACKAGE_DATA}")
file(MAKE_DIRECTORY "${PACKAGE_DATA}")

# -----------------------------------------------------------------------------
# Windows installer
# -----------------------------------------------------------------------------

if(PLATFORM STREQUAL "Windows")

    set(INSTALL_PREFIX "${PACKAGE_DATA}")

    execute_process(
        COMMAND "${CMAKE_COMMAND}"
            --install "${BUILD_DIR}"
            --prefix "${INSTALL_PREFIX}"
            --config Release
        RESULT_VARIABLE INSTALL_RESULT
    )

    if(NOT INSTALL_RESULT EQUAL 0)
        message(FATAL_ERROR
            "CMake install step failed"
        )
    endif()

    find_program(WINDEPLOYQT_EXECUTABLE
        NAMES windeployqt.exe windeployqt
        HINTS "$ENV{QT_BIN_DIR}" "$ENV{QT_ROOT}/bin"
        REQUIRED
    )

    set(APP_EXECUTABLE "${PACKAGE_DATA}/bin/RollScript.exe")

    if(NOT EXISTS "${APP_EXECUTABLE}")
        message(FATAL_ERROR
            "Installed application not found: ${APP_EXECUTABLE}"
        )
    endif()

    execute_process(
        COMMAND "${WINDEPLOYQT_EXECUTABLE}"
            --release
            --compiler-runtime
            --dir "${PACKAGE_DATA}/bin"
            "${APP_EXECUTABLE}"
        RESULT_VARIABLE DEPLOY_RESULT
    )

    if(NOT DEPLOY_RESULT EQUAL 0)
        message(FATAL_ERROR
            "windeployqt failed for RollScript.exe"
        )
    endif()

    set(INSTALLER_OUTPUT
        "${BUILD_DIR}/RollScript-${PROJECT_VERSION}-Windows-x64-Setup.exe"
    )

# -----------------------------------------------------------------------------
# Linux installer
# -----------------------------------------------------------------------------

else()

    execute_process(
        COMMAND "${CMAKE_COMMAND}" -E env
            "DESTDIR=${PACKAGE_DATA}"
            "${CMAKE_COMMAND}" --install "${BUILD_DIR}" --prefix / --config Release
        RESULT_VARIABLE INSTALL_RESULT
    )

    if(NOT INSTALL_RESULT EQUAL 0)
        message(FATAL_ERROR
            "CMake install step failed"
        )
    endif()

    set(INSTALLER_OUTPUT
        "${BUILD_DIR}/RollScript-${PROJECT_VERSION}-Linux-x86_64-Setup.run"
    )

endif()

# -----------------------------------------------------------------------------
# Create offline installer
# -----------------------------------------------------------------------------

file(MAKE_DIRECTORY "${IFW_CONFIG_DIR}")

execute_process(
    COMMAND "${BINARYCREATOR}" --offline-only
        -c "${IFW_CONFIG_DIR}/config.xml"
        -p "${IFW_PACKAGE_DIR}"
        "${INSTALLER_OUTPUT}"
    WORKING_DIRECTORY "${BUILD_DIR}"
    RESULT_VARIABLE CREATOR_RESULT
)

if(NOT CREATOR_RESULT EQUAL 0)
    message(FATAL_ERROR
        "Qt Installer Framework binarycreator failed"
    )
endif()

if(NOT PLATFORM STREQUAL "Windows")

    file(CHMOD "${INSTALLER_OUTPUT}"
        PERMISSIONS
            OWNER_READ OWNER_WRITE OWNER_EXECUTE
            GROUP_READ GROUP_EXECUTE
            WORLD_READ WORLD_EXECUTE
    )

endif()

message(STATUS
    "Created offline installer: ${INSTALLER_OUTPUT}"
)

