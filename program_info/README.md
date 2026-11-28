# Dazzle Desktop Program Info

This directory contains the desktop application's identity and packaging metadata:

- Display name, application metadata, and branding assets.
- Desktop entry, MIME handlers, and application icons.
- Service endpoints and build-time application configuration.

## Branding assets

The Dazzle-owned source artwork is `dazzle-desktop.svg`. The inherited SVG filename
`org.prismlauncher.PrismLauncher.svg` is retained as a compatibility resource name;
the CMake configuration copies the Dazzle artwork to that expected build resource.

Run the generator with:

```bash
bash program_info/genicons.sh
```

The script resolves its own directory, so it can be launched from the repository root
or another working directory. It requires **Inkscape** for the Linux 256px PNG. If
the relevant tools are installed, it also generates:

- **Windows ICO:** Inkscape, `icotool`, and `oxipng`.
- **macOS ICNS:** Inkscape, `iconutil` (provided by macOS), and `oxipng`.

Platform-specific formats are skipped when their platform tools are unavailable.
The script exits with an error if Inkscape or the source SVG is missing. It also
updates the shared launcher theme SVG.

**Build integration status:** the Desktop build workflow now installs Inkscape and
runs this generator before CMake configuration on Linux and macOS. Linux generates
the 256px PNG used by the package; macOS generates the ICNS resource. Windows ICO
generation is not yet wired into the Windows CI environment, so the inherited ICO
resource remains in use there until its generator dependencies are integrated.
The branding validation workflow checks source files, generator syntax, and
workflow wiring; it does not by itself verify the final packaged icon binaries.

## Compatibility note

The branding migration is intentionally staged. The inherited Prism application ID,
domain, binary name, and several installed asset filenames remain unchanged for
compatibility with existing packaging and configuration paths. They are not claims
that Dazzle Desktop is affiliated with or endorsed by Prism Launcher.

Dazzle Desktop is an independent derivative project. Preserve all upstream
copyright notices and the applicable project and asset licenses when redistributing
the launcher.
