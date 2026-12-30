# Building RollScript

This document describes how to configure and build RollScript from source.

> **Status:** Linux is the primary development platform. The Windows section is a preparation guide and must be completed and verified as part of the Windows port. Do not treat it as a tested Windows build procedure yet.

## General requirements

The current top-level `CMakeLists.txt` declares:

- CMake 3.24 or newer
- Qt 6.5 or newer
- C++ and C compilers supported by the selected Qt 6 kit

RollScript uses Qt 6 components Core, Widgets, Gui, Svg and LinguistTools. Additional third-party and system dependencies are required by individual plugins and must also be installed.

## Linux

### Requirements

Install the following development tools:

- CMake 3.24 or newer
- A C++ compiler compatible with the installed Qt 6 package
- Qt 6 development packages providing Core, Widgets, Gui, Svg and LinguistTools
- Ninja or the platform's default CMake generator
- The development dependencies required by the enabled printer and feature plugins

The exact package names depend on the Linux distribution. The dependency list will be made distribution-specific after the plugin dependency audit.

### Configure

From the repository root:

```bash
cmake -S . -B build/linux-debug -DCMAKE_BUILD_TYPE=Debug
```

For a release configuration:

```bash
cmake -S . -B build/linux-release -DCMAKE_BUILD_TYPE=Release
```

### Build

```bash
cmake --build build/linux-debug --parallel
```

For the release configuration:

```bash
cmake --build build/linux-release --parallel
```

### Run

Run the executable from the build directory according to the generated build layout. The exact executable path depends on the selected generator and configuration.

### AppImage

The project currently defines an `AppDir` target and an `AppImage` target in its CMake configuration. The AppImage workflow and plugin inclusion are being reviewed; do not assume that the current target packages every plugin until that review is complete.

## Windows


Windows support is being prepared. A verified Windows build requires:

- Windows 10 or later (final minimum version to be confirmed)
- Visual Studio with the MSVC C++ toolchain
- A matching Qt 6 MSVC kit
- CMake 3.24 or newer
- The Windows versions of all third-party dependencies required by the plugins

The intended build system is the same cross-platform CMake project used on Linux. Windows-specific compiler, dependency and deployment settings will be kept in platform-specific CMake configuration where necessary.

### Planned configure and build workflow

The final instructions will use a dedicated Windows build directory and a Visual Studio multi-configuration generator. The exact commands, Qt installation path, dependency setup and installer procedure will be added after the Windows build has been implemented and tested.

## Qt Creator

RollScript is a CMake project and can be opened directly in Qt Creator by opening the top-level `CMakeLists.txt`.

CMake Presets will be added to the repository to provide shared, named build configurations. Supported Qt Creator versions can import these presets into the Projects view. Local machine-specific paths should remain in `CMakeUserPresets.json`, which must not be committed.

## Build directories

Use separate build directories for operating systems and configurations. Do not share a build directory between Linux and Windows or between incompatible toolchains.

The planned naming convention is:

```text
build/
  linux-debug/
  linux-release/
  linux-appimage/
  windows-debug/
  windows-release/
  windows-installer/
```

These directories are generated build output and must not be committed.
