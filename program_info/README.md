# Dazzle Desktop Program Info

This directory contains the desktop application's identity and packaging metadata:

- Display name, application metadata, and branding assets.
- Desktop entry, MIME handlers, and application icons.
- Service endpoints and build-time application configuration.

## Branding assets

The Dazzle-owned source artwork is `dazzle-desktop.svg`. The inherited SVG filename
`org.prismlauncher.PrismLauncher.svg` is retained as a compatibility resource name;
the CMake configuration copies the Dazzle artwork to that expected build resource.

Run `genicons.sh` from this directory to regenerate platform icon assets. It uses:

- **Inkscape** to render PNG sizes from the SVG source.
- **icotool** to assemble the Windows ICO.
- **oxipng** to optimize generated PNG files.
- **iconutil** (macOS only) to assemble the macOS ICNS.

Inkscape is required for the Linux 256px PNG. Windows and macOS icon generation
also requires the additional tools listed above. Install the tools for the target
platform before running the script. The script updates the shared launcher theme
SVG as well.

## Compatibility note

The branding migration is intentionally staged. The inherited Prism application ID,
domain, binary name, and several installed asset filenames remain unchanged for
compatibility with existing packaging and configuration paths. They are not claims
that Dazzle Desktop is affiliated with or endorsed by Prism Launcher.

Dazzle Desktop is an independent derivative project. Preserve all upstream
copyright notices and the applicable project and asset licenses when redistributing
the launcher.
