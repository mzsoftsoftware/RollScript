# Building RollScript

RollScript is a CMake project. Qt Creator is the recommended IDE on Linux and Windows.

## Common requirements

- CMake 3.24 or newer
- Ninja
- Qt 6.5 or newer with Core, Widgets, Gui, Svg and LinguistTools
- A C++ compiler supported by the selected Qt kit
- Qt Installer Framework (Qt IFW) for offline installer creation

The Qt version, compiler and architecture must match. Do not mix a Qt MinGW kit with an unrelated MinGW installation.

## Linux

Install a Qt 6 desktop kit, CMake and Ninja. Open the repository's top-level `CMakeLists.txt` in Qt Creator, or configure from a terminal:

```bash
cmake --preset linux-release
cmake --build --preset linux-release
```

The release package presets are separate build presets sharing the same release configure preset:

```bash
cmake --build --preset linux-appimage
cmake --build --preset linux-offline-installer
```

The AppImage target downloads linuxdeploy and its Qt plugin into the build directory. The offline installer target requires `binarycreator` from Qt Installer Framework. If Qt IFW is not on `PATH`, set `QTIFW_ROOT` to the Qt Installer Framework installation directory (the directory containing `bin/`).

## Windows 10 and Windows 11

Supported Windows target platforms are Windows 10 and Windows 11. Windows 7 and Windows 8.x are not supported by this Qt 6 build.

Install the following through the Qt Online Installer:

- Qt Creator
- A Qt 6 MinGW-w64 x64 desktop kit
- The matching MinGW-w64 compiler/toolchain component
- Qt Installer Framework

Also install CMake and Ninja. Select the matching MinGW kit in Qt Creator. For command-line builds, ensure the matching MinGW `bin` directory, Qt `bin` directory, CMake and Ninja are available through `PATH`. Set `CMAKE_PREFIX_PATH` to the matching Qt installation if CMake cannot locate Qt. Set `QT_BIN_DIR` to the matching Qt `bin` directory if `windeployqt` is not on `PATH`.

```powershell
cmake --preset windows-release
cmake --build --preset windows-release
cmake --build --preset windows-offline-installer
```

The installer preset creates a self-contained offline setup executable using Qt IFW. `windeployqt` is used to collect Qt runtime libraries and compiler runtime dependencies. The MinGW and Qt versions used for the build must be the same versions selected in the Qt kit.

## Qt Creator

Open the repository's top-level `CMakeLists.txt`. Qt Creator can use the checked-in CMake Presets; select a kit matching the preset's operating system, architecture, Qt version and compiler. Machine-specific paths should not be committed. If needed, put local overrides in `CMakeUserPresets.json` (ignored by Git).

## Build directories

Each preset uses a separate build directory under `build/`. Do not share a build directory between operating systems, compilers or incompatible Qt kits.
