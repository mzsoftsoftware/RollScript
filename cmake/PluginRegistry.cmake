# -----------------------------------------------------------------------------
# RollScript plugin registry
# -----------------------------------------------------------------------------

function(rollscript_register_plugin)

    set(options)

    set(oneValueArgs
        TARGET
        TYPE
        INSTALL_DESTINATION
    )

    set(multiValueArgs)

    cmake_parse_arguments(
        PLUGIN
        "${options}"
        "${oneValueArgs}"
        "${multiValueArgs}"
        ${ARGN}
    )

    if(NOT PLUGIN_TARGET)
        message(FATAL_ERROR
            "rollscript_register_plugin: TARGET is required"
        )
    endif()

    if(NOT TARGET "${PLUGIN_TARGET}")
        message(FATAL_ERROR
            "rollscript_register_plugin: Target does not exist: "
            "${PLUGIN_TARGET}"
        )
    endif()

    if(NOT PLUGIN_TYPE)
        message(FATAL_ERROR
            "rollscript_register_plugin: TYPE is required"
        )
    endif()

    if(NOT PLUGIN_TYPE MATCHES "^(FEATURE|PRINTER)$")
        message(FATAL_ERROR
            "rollscript_register_plugin: Invalid plugin type: "
            "${PLUGIN_TYPE}"
        )
    endif()

    if(NOT PLUGIN_INSTALL_DESTINATION)
        message(FATAL_ERROR
            "rollscript_register_plugin: INSTALL_DESTINATION is required"
        )
    endif()

    get_property(
        REGISTERED_PLUGINS
        GLOBAL
        PROPERTY ROLLSCRIPT_REGISTERED_PLUGIN_TARGETS
    )

    if(PLUGIN_TARGET IN_LIST REGISTERED_PLUGINS)
        message(FATAL_ERROR
            "Plugin target is already registered: ${PLUGIN_TARGET}"
        )
    endif()

    set_target_properties(
        "${PLUGIN_TARGET}"
        PROPERTIES
            ROLLSCRIPT_PLUGIN_TYPE
                "${PLUGIN_TYPE}"

            ROLLSCRIPT_PLUGIN_INSTALL_DESTINATION
                "${PLUGIN_INSTALL_DESTINATION}"
    )

    set_property(
        GLOBAL
        APPEND
        PROPERTY ROLLSCRIPT_REGISTERED_PLUGIN_TARGETS
            "${PLUGIN_TARGET}"
    )

    message(STATUS
        "Registered ${PLUGIN_TYPE} plugin: ${PLUGIN_TARGET}"
    )

endfunction()


function(rollscript_get_registered_plugins OUTPUT_VARIABLE)

    get_property(
        REGISTERED_PLUGINS
        GLOBAL
        PROPERTY ROLLSCRIPT_REGISTERED_PLUGIN_TARGETS
    )

    set(
        "${OUTPUT_VARIABLE}"
        "${REGISTERED_PLUGINS}"
        PARENT_SCOPE
    )

endfunction()
