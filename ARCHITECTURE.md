# RollScript Architecture

This document describes the architecture currently implemented in the RollScript repository. It is intended as an overview for contributors and developers who want to understand the main components and their responsibilities.

The implementation may evolve. This document describes the current design, not a promise that every internal interface is already a stable public API.

## 1. Technology and High-Level Structure

RollScript is a C++ desktop application built with Qt 6 and CMake.

The repository is organized around these main areas:

| Area | Responsibility |
| --- | --- |
| `Application/` | Desktop application, document handling, plugin management, printer management, rendering and GUI |
| `Core/` | Shared interfaces and base classes for plugins, blocks, printers, rendering, USB access, licensing and errors |
| `Common/` | Shared information and metadata types |
| `Plugins/Features/` | Feature plugins that provide individual label blocks |
| `Plugins/Printers/` | Printer plugins that implement printer-specific behavior |
| `Packaging/` | Linux packaging and application metadata |
| `docs/` | Project documentation and images |

The top-level CMake project assembles the application, core library and plugin targets.

## 2. Application Context and Startup

`ApplicationContext` is the central owner and access point for the application's main services.

During initialization it creates and initializes, in order:

1. The single-instance lock
2. The translation manager
3. The plugin manager
4. The built-in and plugin license providers
5. The feature block manager
6. The USB manager
7. The printer manager
8. The RollScript renderer

Initialization stops when a required service reports an error. The application context exposes the initialized services to the rest of the application.

The main window and GUI use these services; they do not implement printer-specific protocols or feature-block rendering themselves.

## 3. Plugin System

RollScript uses Qt's plugin system and `QPluginLoader` to load plugins dynamically.

The plugin manager searches the application's plugin directory for two categories:

- `plugins/printers`
- `plugins/features`

The plugin libraries expose Qt plugin metadata and implement the relevant interfaces.

### 3.1 Base Plugin Interface

`IPlugin` is the common base interface. It provides access to plugin information and the common error-reporting behavior.

Specialized plugin interfaces derive from it:

- `IFeaturePlugin`
- `IPrinterPlugin`

The application maintains registries for printer plugins, feature plugins and license providers.

### 3.2 Feature Plugins and Feature Blocks

A feature plugin can also implement `IFeatureBlock`. This allows a plugin to provide a label block type to the application.

`IFeatureBlock` creates three separate objects for its block type:

- A GUI widget for editing the block
- A document object for storing the block's data
- A renderer for drawing the block

The `FeatureBlockManager` discovers feature blocks exposed by registered feature plugins and makes their factories available to the rest of the application.

The current feature plugins provide:

- Text blocks
- Image blocks
- QR-code blocks
- Barcode blocks

This separation keeps block-specific editing, persistence and rendering code inside the corresponding plugin.

### 3.3 Printer Plugins

A printer plugin implements `IPrinterPlugin`. It provides printer metadata, identifies USB devices it supports, creates the printer media definitions and implements the printer lifecycle and print operation.

The current printer plugin is the DYMO LabelPOINT 350 plugin.

Printer-specific communication belongs in the printer plugin and its supporting classes, rather than in the general label editor.

### 3.4 Plugin Lifetime

The `PluginManager` retains the `QPluginLoader` objects for loaded plugin libraries. The plugin instances therefore remain backed by their loaded libraries while the application uses them.

Plugin interfaces are currently internal project interfaces. A stable, versioned public plugin API is a future goal and should not be assumed yet.

## 4. Document Model

`RollScriptDocument` represents the currently edited label document.

It owns:

- `RollScriptDocumentSettings`
- `RollScriptDocumentBlocks`

The settings describe document-level configuration, including printer media selection. The blocks collection maintains the ordered list of block document objects.

Each block document is created by the matching feature block factory. It stores the block-specific data and implements JSON serialization and deserialization through `loadFromJson()` and `saveToJson()`.

The document file extension is `.rollscript`. The current block collection serialization uses version `1` and stores each block's plugin identifier in the `pluginId` field.

This plugin identifier is required to recreate the matching block document when a document is loaded.

The document format and its error handling are still subject to the reliability work described in the roadmap. The current format should not be treated as a finalized, permanently stable interchange specification.

## 5. Rendering Pipeline

`RollScriptRenderer` converts the document model into a `QImage` suitable for preview and printing.

The current rendering flow is:

1. Obtain the active printer and the selected printer media.
2. Create render-device information from the printer and media.
3. Calculate the label layout.
4. Add the document blocks to the layout in document order.
5. Resolve each block's renderer through the feature block manager.
6. Allocate the target image.
7. Render each block into the rendering context.
8. Finalize the image.

The renderer is independent of the individual block implementations. Each feature plugin supplies its own renderer through the feature block interface.

## 6. Printer and USB Handling

The `USBManager` scans for USB devices and provides the discovered device information.

The `PrinterManager` asks the printer plugin registry which plugin supports each discovered USB device. For recognized devices it creates a `PrinterInstanceUSB`.

The printer manager owns the discovered printer instances and controls switching between them.

### One Active Printer

RollScript supports one active printer connection in the normal interactive workflow.

The `PrinterManager` manages exactly one current `PrinterInstance`. When switching printers, it closes the currently active instance before opening the newly selected one.

Printer plugins therefore operate on one active printer instance in the standard workflow. Multiple simultaneously opened printers are not supported by the standard print workflow.

Features requiring multiple printers (for example batch printing) must implement their own printer lifecycle management.

## 7. Error Handling

Core and application services use `RollScriptErrorOwner` to expose structured errors and preserve nested error causes.

Services generally report failures through their return values, error objects and Qt signals. The application context handles initialization failures, while GUI components react to service-level error signals.

Error reporting and diagnostics are part of the ongoing reliability work. Contributors should preserve the existing error propagation approach when extending the application.

## 8. Translations

The application and its components use Qt translation files.

The repository currently contains German and English translation sources for the application, core and individual plugins. The translation manager loads the relevant translations, including plugin translations.

New user-visible strings should follow the existing Qt translation approach rather than being hard-coded for one language.

## 9. Build System

The project uses a single top-level CMake project to assemble the application, core components and plugins.

Platform-specific configuration and packaging may differ between Linux and Windows, but the intention is to keep shared application and plugin targets in the common CMake project.

Build presets and a clearer separation of platform-specific deployment logic are part of the current build and release preparation.

## 10. Current Constraints and Future Work

The following points are important when extending the architecture:

- The standard print workflow supports one active printer connection.
- Feature blocks separate their editing widget, document representation and renderer.
- Document blocks identify their implementation through a plugin identifier.
- The plugin interfaces are evolving and are not yet a guaranteed stable public API.
- Document format robustness and image resource portability require further review.
- Platform-specific packaging and hardware behavior must be validated on the actual target systems.

See [ROADMAP.md](ROADMAP.md) for the current priorities.
