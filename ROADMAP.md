# RollScript Roadmap

This roadmap describes the current development direction of RollScript.

It distinguishes functionality already present in the repository from work that is planned or being prepared. Priorities may change as the project evolves and community feedback is received.

## Implemented

The current codebase includes:

- Core application and label editor
- Block-based label design
- Text blocks
- Image blocks
- QR-code blocks
- Barcode blocks
- Continuous-roll label support
- Label width, margins and minimum label length settings
- Printer selection and USB device discovery
- Plugin architecture for feature and printer plugins
- DYMO LabelPOINT 350 printer plugin
- Linux development build and an available Linux AppImage release
- German and English application translations

Implemented functionality is not automatically a statement that every feature has been validated on every supported operating system or hardware configuration.

## Current Focus

The immediate focus is preparing RollScript for a reliable and clearly documented release on Linux and Windows.

### Build and release engineering

- Review and complete plugin installation and deployment for all feature plugins
- Establish reproducible Linux build and packaging procedures
- Prepare a native Windows build using MSVC and Qt 6
- Prepare Windows deployment and installer packaging
- Add and maintain Linux and Windows build automation
- Verify that packaged releases contain all required runtime dependencies and plugins

### Reliability and document handling

- Review document loading and saving for robust error handling
- Improve validation of document data and unsupported or malformed input
- Ensure saving does not leave partially written documents after an error
- Review handling of image resources and document portability
- Improve error reporting and diagnostics

### Hardware validation

- Verify DYMO LabelPOINT 350 discovery, connection and printing on target Linux systems
- Verify USB access and required permissions on Linux
- Validate the Windows USB driver and printing workflow
- Document known hardware and operating-system limitations

### Documentation

- Keep the README, build instructions, architecture description and roadmap aligned with the implementation
- Document installation and usage for released platforms
- Expand developer documentation where interfaces are sufficiently stable

## Plugin Ecosystem

Longer-term goals include:

- Define and document a stable public plugin API
- Provide plugin developer documentation and examples
- Enable community-developed plugins
- Add further printer plugins based on demand
- Add further feature plugins based on demand

The current plugin interfaces and implementation are evolving. A stable public API should only be announced after compatibility expectations and versioning have been defined.

## Future Possibilities

Possible future areas include:

- Additional printing workflows
- Import and export functionality
- Improved project and label management
- Additional languages
- Additional platforms, subject to demand and available maintenance capacity

These are possibilities, not release commitments.

## Priorities

The current order of priority is:

1. Make the existing Linux application and packaging reliable.
2. Establish and validate the Windows build and packaging.
3. Validate printer workflows on both target platforms.
4. Improve document reliability and portability.
5. Complete user and developer documentation.
6. Evaluate further plugins and functionality based on real-world demand.

The exact order may be adjusted when technical findings or user feedback justify a change.
