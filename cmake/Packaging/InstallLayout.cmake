
# -----------------------------------------------------------------------------
# RollScript installation layout
# -----------------------------------------------------------------------------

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

