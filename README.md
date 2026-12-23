# BuckMe Extensions

This is the **extension registry** for
[BuckMe](https://github.com/bytarchlabs/buckme): a public repo of
extensions published as GitHub Releases, installable from the app's
marketplace (**Settings → Extensions → Marketplace**).

If you want to **write** an extension, start with the documentation repo:
[bytarchlabs/buckme-extension-docs](https://github.com/bytarchlabs/buckme-extension-docs).

## What an extension is

A plain source bundle: a `manifest.json` plus Dart files, attached as
release assets. No APK, no review, no server. The host validates the
manifest at install, interprets the source with a full Flutter Material
bridge, and renders the resulting widgets inside the app.

## This repo's layout

```
manifest.json     # the extension's contract (id, version, entrypoint, permissions)
lib/main.dart     # the entrypoint: Widget build(BuildContext context) { ... }
lib/ext_api.dart  # the host API stub (analyzable copy; never runs)
```

Releases are tagged `<id>@<version>` (e.g. `com.example.weather@1.1.0`) and
carry the bundle as release assets with `/` encoded as `__` in the asset
name (`lib/main.dart` -> `lib__main.dart`).

## Extensions here

| Extension | Version | What it does |
| --- | --- | --- |
| Weather (`com.example.weather`) | 1.1.0 | Stock-app style forecast for Belize City from Open-Meteo: gradient header, hourly strip, 7-day bar chart, details grid. |

## For future agents (human or AI)

This repo is deliberately minimal. Rules that keep it working:

- **One folder per extension** at the repo root (or a folder per extension
  if several share the repo; the host discovers releases by tag, not by
  folder, so the layout is for humans).
- **Every release is a full bundle.** Do not publish a diff or a partial
  set of assets: the host fetches only the release's assets and needs
  `manifest.json` plus every source file the entrypoint imports
  transitively.
- **The tag must match the manifest.** `com.example.weather@1.1.0` must
  contain a manifest with `id: com.example.weather`, `version: 1.1.0`. A
  mismatch is hidden from the marketplace listing, not corrected.
- **Bump the version for every release.** Installing the same id replaces
  the record; the version is how users see there is an update.
- **No `integrity.json`.** Hash matching was removed from the host; the
  file is ignored if present. Do not regenerate it.
- **Validate before publishing**: `dart run tool/extension_cli.dart
  validate <folder>` from the app repo runs the same checks install does.
- **The host API stub is a copy, not an import.** `lib/ext_api.dart` exists
  so the file analyzes standalone; the host replaces it at load with a
  generated wrapper. Keep it in sync with the signatures you call.
- **Test on the phone before publishing.** The CLI validator is static; it
  cannot tell you whether the widgets you named are bridged or whether the
  UI renders. Install the bundle locally and open the extension screen.

## Releasing an update

1. Bump `version` in `manifest.json`.
2. Commit the sources.
3. Tag `<id>@<version>` and push the tag.
4. Attach `manifest.json` and the `__`-encoded source files as release
   assets.

The marketplace lists the repo's releases with a valid manifest; users see
the new version on next refresh.
