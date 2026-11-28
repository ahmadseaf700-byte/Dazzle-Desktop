# Dazzle Desktop Program Info

This directory contains the desktop application's identity and packaging metadata:

- Display name, application metadata, and branding assets.
- Desktop entry, MIME handlers, and application icons.
- Service endpoints and build-time application configuration.

## Branding assets

The Dazzle-owned source artwork is `dazzle-desktop.svg`. The inherited SVG filename
`org.prismlauncher.PrismLauncher.svg` is retained as a compatibility resource name;
the CMake configuration copies the Dazzle artwork to that expected build resource.

Run the generator with an explicit platform target:

```bash
bash program_info/genicons.sh linux
bash program_info/genicons.sh windows
bash program_info/genicons.sh macos
```

The script resolves its own directory, so it can be launched from the repository root
or another working directory. Each target requires **Inkscape** to rasterize the
source SVG:

- **Linux:** generates the AppID-compatible 256px PNG.
- **Windows:** generates a multi-size ICO using Python and Pillow.
- **macOS:** generates an ICNS using `iconutil` (provided by macOS) and `oxipng`.

The `all` target remains available for local development and generates formats
supported by the current host. The script exits with an error when a requested
target's required tools are missing. Every target also updates the shared launcher
theme SVG.

**Build integration status:** the Desktop build workflow now generates the platform
icon before CMake configuration on all three operating-system families. Linux
installs Inkscape and generates the PNG; macOS installs Inkscape and oxipng and
generates ICNS; Windows sets up Python/Pillow, installs Inkscape, and generates ICO.
The branding validation workflow checks source files, generator syntax, and
workflow wiring; successful build jobs are still required to verify packaged outputs.

## Compatibility note

The branding migration is intentionally staged. The inherited Prism application ID,
domain, binary name, and several installed asset filenames remain unchanged for
compatibility with existing packaging and configuration paths. They are not claims
that Dazzle Desktop is affiliated with or endorsed by Prism Launcher.

Dazzle Desktop is an independent derivative project. Preserve all upstream
copyright notices and the applicable project and asset licenses when redistributing
the launcher.
