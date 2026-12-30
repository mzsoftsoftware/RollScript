# RollScript

**Open-source software for designing and printing labels on continuous rolls.**

[![Website](https://img.shields.io/badge/Website-rollscript.mzsoft.de-243b53)](https://rollscript.mzsoft.de)
[![License](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

RollScript is a cross-platform label printing application focused on continuous label media.

It is designed from the beginning to be modular and extensible. Printer support and application features are implemented through a plugin architecture, allowing RollScript to grow without turning the core application into a monolithic codebase.

> **Development status:** RollScript is under active development. Linux is the primary development platform. Windows support and release packaging are being prepared; Windows is not yet a supported release platform.

**Project website:** <https://rollscript.mzsoft.de>

![RollScript main window](docs/images/rollscript-main-window.png)

## Why RollScript?

RollScript is intended for users who want a native desktop application for designing and printing labels on continuous-roll printers without depending on proprietary vendor software.

The project focuses on:

- Linux desktop users and open-source workflows
- Continuous-roll label media
- An extensible architecture for printer support
- Feature plugins for different label content
- A maintainable C++ and Qt 6 codebase

## Features

The current codebase includes:

- Block-based label design
- Text blocks
- Image blocks
- QR-code blocks
- Barcode blocks
- Configurable label width and margins
- Minimum label length configuration
- Printer selection and printer discovery
- A plugin-based architecture for features and printers

The feature set and user experience will continue to evolve.

## Supported Printers

### DYMO LabelPOINT 350

The first printer supported by RollScript is the **DYMO LabelPOINT 350**.

Printer support is implemented as a separate printer plugin. This architecture allows additional printers to be added without modifying the core application.

Hardware compatibility and required device permissions can vary between operating systems and distributions. See the build and setup documentation as it becomes available.

## Platforms

| Platform | Status |
| --- | --- |
| Linux | Primary development platform; Linux AppImage release available |
| Windows | Port and release packaging in preparation; not yet a supported release platform |
| macOS | Not part of the current release scope |

For released binaries, see [GitHub Releases](https://github.com/mzsoftsoftware/RollScript/releases).

## Plugin Architecture

RollScript uses a plugin-based architecture for extending the application. Plugins are separated into categories, including:

- Printer plugins
- Feature plugins

The current feature plugins provide text, image, QR-code and barcode blocks. The DYMO LabelPOINT 350 integration is provided by a printer plugin.

The long-term goal is to make it possible for the community to develop and distribute additional plugins.

More information can be found in [ARCHITECTURE.md](ARCHITECTURE.md). Plugin developer documentation will be expanded as the plugin API becomes stable.

## Technology

RollScript is written in:

- **C++**
- **Qt 6**
- **CMake**

The project focuses on clean separation of responsibilities, low coupling, modularity and cross-platform development.

The coding conventions are documented in:

- [CODING_STYLE.md](CODING_STYLE.md)
- [CODING_STYLE_SOURCE.md](CODING_STYLE_SOURCE.md)
- [CODING_STYLE_HEADER.md](CODING_STYLE_HEADER.md)

## Building

RollScript uses CMake. The minimum versions currently declared by the project are:

- CMake 3.24
- Qt 6.5

The exact dependencies and platform-specific build instructions are being consolidated in [BUILDING.md](BUILDING.md).

For a quick Linux development build, with the required Qt 6 components and other dependencies installed:

```bash
git clone https://github.com/mzsoftsoftware/RollScript.git
cd RollScript

cmake -S . -B build/linux-debug -DCMAKE_BUILD_TYPE=Debug
cmake --build build/linux-debug --parallel
```

This is a development build, not a complete deployment or packaging procedure. Use the documented release workflow when preparing distributable binaries.

## Contributing

Contributions are welcome. You can help by:

- Reporting bugs
- Suggesting features
- Improving documentation
- Improving the user interface
- Adding printer support
- Developing plugins
- Testing RollScript with different hardware

Before contributing code, please read [CONTRIBUTING.md](CONTRIBUTING.md) and the coding style documentation.

For larger changes, opening an issue first is recommended so that the proposed approach can be discussed before implementation.

## Community

Use [GitHub Discussions](https://github.com/mzsoftsoftware/RollScript/discussions) for questions, ideas and general discussions.

Use [GitHub Issues](https://github.com/mzsoftsoftware/RollScript/issues) for bug reports and concrete feature requests.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for planned features and development goals.

The roadmap is intentionally flexible and will evolve together with the project and community feedback.

## Security

Please do not report security vulnerabilities through public GitHub Issues or Discussions.

For security-related reports, please see [SECURITY.md](SECURITY.md).

## License

RollScript is open-source software licensed under the [Apache License 2.0](LICENSE).

## About

RollScript is developed and maintained by **MZ Software GmbH**.

For more information about MZ Software GmbH, visit <https://www.mzsoft.de>.
