# rules_electron

[![BCR](https://img.shields.io/badge/BCR-rules__electron-14B8A6?style=flat-square&labelColor=1B1240)](https://registry.bazel.build/modules/rules_electron)
[![CI](https://img.shields.io/github/actions/workflow/status/itstar-tech/rules_electron/ci.yml?branch=main&style=flat-square&label=CI&labelColor=1B1240&color=5EEAD4)](https://github.com/itstar-tech/rules_electron/actions/workflows/ci.yml)
[![Bazel](https://img.shields.io/badge/Bazel-%3E%3D8.0.0-BE49F0?style=flat-square&labelColor=1B1240)](https://bazel.build/)
[![License](https://img.shields.io/badge/License-Apache--2.0-14B8A6?style=flat-square&labelColor=1B1240)](LICENSE)

Hermetic Bazel rules (bzlmod) for packaging and running Electron applications with `electron-builder` and `block-network`.

## Quickstart (Bzlmod)

```starlark
# MODULE.bazel
bazel_dep(name = "rules_electron", version = "0.1.0")
bazel_dep(name = "aspect_rules_js", version = "3.1.2")
bazel_dep(name = "platforms", version = "0.0.11")

builder_tools = use_extension("@rules_electron//:extensions.bzl", "builder_tools")
builder_tools.builder()
use_repo(builder_tools, "electron_builder_tools")

caches = use_extension("@rules_electron//:extensions.bzl", "electron_caches")
caches.cache(package_json = "//:package.json", platforms = {"linux": ["x64", "arm64"], "macos": ["x64", "arm64"]})
use_repo(caches, "electron_cache_v37_6_1")
```

`platforms` must list every platform and arch the app packages: here `tar.gz`/`appimage` (Linux) and `dmg` (macOS) for `x64` and `arm64`.

```starlark
# BUILD.bazel
load("@npm//:defs.bzl", "npm_link_all_packages")
load("@rules_electron//:defs.bzl", "electron_app")

npm_link_all_packages(name = "node_modules")

electron_app(
    name = "my_app",
    bundles = {"app": ":app_files"},
    node_modules = ":node_modules",
    package_json = "package.json",
    electron_builder_config = "electron-builder.json",
    electron_cache = "@electron_cache_v37_6_1",
    builder_tools = "@electron_builder_tools",
    targets = ["tar.gz", "appimage", "dmg"],
    archs = ["x64", "arm64"],
)
```

Run `bazel build //:my.package` for Linux/Windows artifacts and macOS archives (`mac:zip`, `mac:tar.gz`), `bazel build //:my.package.macos` for macOS artifacts, or `bazel run //:my.dev` to launch in development mode (`electron_app` strips the required `_app` suffix from `name` when generating targets). See `e2e/app` for a complete working module and [docs/api/defs.md](docs/api/defs.md) for the full API reference (or [llms.txt](llms.txt) for a concise agent reference).

## Rules

- `electron_app`: standard target family for one app (bundles in, packaged artifacts out, dev target).
- `electron_builder`: one packaged artifact per `electron-builder` target/arch, with the network blocked.
- `electron_dev`: development launcher (`bazel run`).
- `node_addon`: macOS N-API addon linking against Electron's Node headers.

## Hermeticity

Every input that `electron-builder` would download is pre-pinned by SHA-256 and fetched by Bazel instead:

- The Electron binary, via the `electron_caches` extension (official release zips verified against `SHASUMS256.txt`).
- The packaging toolsets (AppImage, WinCodeSign, NSIS, dmgbuild), via the `builder_tools` extension (`electron-builder-binaries` releases; `dmgbuild` hashes match those embedded in `electron-builder`).
- Ad-hoc macOS signing on Linux/macOS via `rcodesign`, encapsulated in the internal `rcodesign_tools` extension.

Linux and Windows packaging actions run sandboxed with `block-network`: `HOME`/`XDG` are redirected into the staging area, a missing toolset fails the build naming it, and a post-run receipt fails the build if anything wrote to the redirected profile.

macOS `dmg`/`mas`/`pkg` targets mount and write a disk image volume and run host signing/`productbuild` tools, so they run without the sandbox. Bazel does not block the network for unsandboxed actions: these targets stay offline only because every input is pre-pinned, and they keep `HOME` redirection and the profile receipt.

Remaining platform requirements (offline, host-provided): macOS signing identities for signed `mas`/`pkg` builds, and Wine for Windows icon stamping from Linux/macOS (disabled by default; `ELECTRON_BUILDER_WINE=1` re-enables it on runners that have Wine).

## Dev target

`bazel run //:my.dev` stages the bundles into `dist/`, the `resources` at their package-relative paths, rewrites the staged `package.json` `main` to `app_main`, extracts the pinned Electron zip for the host OS and CPU (`electron_app` selects it from `electron_cache`; a bare `electron_dev` takes it via a `select()`), symlinks the linked `node_modules`, and launches the app. Stdio is inherited and `Ctrl+C` reaches the app. The stage is removed on exit.

Requirements:

- `electron_caches` must include the host's platform and arch (the dev target picks it with a `select()` on OS and CPU).
- `7zip-bin` must be a dependency of the app (the packager and dev launcher use `7za` to extract the pinned toolsets).

### HMR with a dev server

Staged bundles are a snapshot: an edit needs another `bazel run`. With `dev_server` the renderer is served live instead. The attribute takes any executable that serves the renderer with HMR: a [rules_vite](https://github.com/itstar-tech/rules_vite) `vite_run` target is the natural fit, since it runs Vite against the real workspace tree:

```starlark
load("@rules_vite//:defs.bzl", "vite_run")

vite_run(
    name = "renderer.dev",
    args = ["--port", "5173", "--strictPort"],
    node_modules = ":node_modules",
)

electron_app(
    name = "my_app",
    dev_server = ":renderer.dev",
    # dev_server_url = "http://localhost:5173",
    # dev_server_env = "VITE_DEV_SERVER_URL",
    ...
)
```

`bazel run //:my.dev` starts the server from the same runfiles tree, waits until `dev_server_url` answers, and launches Electron with the URL exported as `dev_server_env`. The server gets its own `RunEnvironmentInfo` and does not inherit the app's `env`: that one is for Electron and packaging (a `NODE_ENV=production` there would otherwise turn Vite's Fast Refresh into full page reloads).

The renderer bundle is not staged, so the launch skips its build; main, preload, and `resources` are staged as before. Either process exiting shuts the other down (`SIGTERM`, then `SIGKILL` after 3s), and the server's own exit cleanup runs as part of it.

The main process owns the last step: load the URL when the variable is set and fall back to the staged renderer otherwise.

```js
const devServerUrl = process.env.VITE_DEV_SERVER_URL;
if (devServerUrl) {
  mainWindow.loadURL(devServerUrl);
} else {
  mainWindow.loadFile(path.join(__dirname, "../dist/index.html"));
}
```

Pin the port (`--strictPort`) so `dev_server_url` stays truthful: with Vite's default port fallback the driver would wait on a URL nobody serves. Packaging ignores `dev_server` entirely.

## Common errors and fixes

- **`electron_app(...): target ... requires packaging toolsets`**: targets like `appimage`, `dmg`, `nsis`, or `portable` require `builder_tools`. Declare `builder_tools = use_extension("@rules_electron//:extensions.bzl", "builder_tools")`, call `builder_tools.builder()`, `use_repo(builder_tools, "electron_builder_tools")`, and pass `builder_tools = "@electron_builder_tools"` to `electron_app()`.
- **Network error / `block-network` during `ElectronBuilder`**: `electron-builder` tried to download Electron or a toolset because `electron_cache` or `builder_tools` was omitted or missing the target platform/arch. Add the platform and arch to `caches.cache(package_json = "//:package.json", platforms = {...})` in `MODULE.bazel` and pass `electron_cache = "@electron_cache_v<major>_<minor>_<patch>"`.
- **`packager: 7za required` / `7zip-bin not resolvable`**: add `7zip-bin` to `devDependencies` in `package.json`, regenerate `pnpm-lock.yaml`, and ensure `node_modules = ":node_modules"` is passed to `electron_app()`.
- **macOS `dmg`/`mas`/`pkg` skipped or failing on Linux**: disk-image and Apple signing targets set `target_compatible_with = ["@platforms//os:macos"]` and waive the sandbox to mount DMG volumes and invoke host Xcode signing tools. Use `mac:zip` or `mac:tar.gz` to package macOS archives on Linux (signed ad hoc with `rcodesign`).
- **Windows icon stamping on Linux/macOS**: Wine is disabled by default so Linux CI stays hermetic. Set `env = {"ELECTRON_BUILDER_WINE": "1"}` only on runners that provide Wine.
- **`node_headers: no sha256 for Electron <version>`**: `node_addon` compiles against Electron's Node headers. rules_electron pins a few versions; for any other, pass the SHA-256 of `node-v<version>-headers.tar.gz` as `sha256` to `node_headers(...)` in `MODULE.bazel`.
