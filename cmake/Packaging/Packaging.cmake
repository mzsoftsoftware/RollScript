
# -----------------------------------------------------------------------------
# RollScript packaging
# -----------------------------------------------------------------------------

include("${CMAKE_CURRENT_LIST_DIR}/InstallLayout.cmake")

if(UNIX AND NOT APPLE)
    include("${CMAKE_CURRENT_LIST_DIR}/AppImage/AppImage.cmake")
endif()

include("${CMAKE_CURRENT_LIST_DIR}/QtIFW/QtIFW.cmake")

