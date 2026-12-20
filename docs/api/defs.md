<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Public API of rules_electron.

<a id="electron_builder"></a>

## electron_builder

<pre>
load("@rules_electron//:defs.bzl", "electron_builder")

electron_builder(<a href="#electron_builder-name">name</a>, <a href="#electron_builder-resources">resources</a>, <a href="#electron_builder-app_main">app_main</a>, <a href="#electron_builder-arch">arch</a>, <a href="#electron_builder-builder_cache">builder_cache</a>, <a href="#electron_builder-bundles">bundles</a>, <a href="#electron_builder-codesign">codesign</a>, <a href="#electron_builder-config">config</a>,
                 <a href="#electron_builder-electron_cache">electron_cache</a>, <a href="#electron_builder-extra_env">extra_env</a>, <a href="#electron_builder-native_addons">native_addons</a>, <a href="#electron_builder-node_modules">node_modules</a>, <a href="#electron_builder-package_json">package_json</a>,
                 <a href="#electron_builder-packaged_node_modules">packaged_node_modules</a>, <a href="#electron_builder-renderer_bundle">renderer_bundle</a>, <a href="#electron_builder-renderer_entrypoints">renderer_entrypoints</a>, <a href="#electron_builder-renderer_subdir">renderer_subdir</a>,
                 <a href="#electron_builder-runner">runner</a>, <a href="#electron_builder-scripts">scripts</a>, <a href="#electron_builder-target">target</a>)
</pre>



**ATTRIBUTES**


| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="electron_builder-name"></a>name |  A unique name for this target.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="electron_builder-resources"></a>resources |  Additional resource files/dirs staged preserving their package-relative paths.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="electron_builder-app_main"></a>app_main |  Main-process entry point inside the package.   | String | optional |  `"index.js"`  |
| <a id="electron_builder-arch"></a>arch |  Target architecture: x64, arm64, ia32, armv7l, universal.   | String | optional |  `"x64"`  |
| <a id="electron_builder-builder_cache"></a>builder_cache |  The pinned packaging toolset archives (@electron_builder_tools filegroups); pre-populates ELECTRON_BUILDER_CACHE so no toolset is downloaded.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="electron_builder-bundles"></a>bundles |  Bundle output directories staged into dist/ (main, preload, renderer).   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="electron_builder-codesign"></a>codesign |  rcodesign for macOS targets packaged off a Mac: the app is signed ad hoc before archiving, since Apple Silicon kills an arm64 binary whose signature no longer matches.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="electron_builder-config"></a>config |  electron-builder.json config file.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="electron_builder-electron_cache"></a>electron_cache |  The pinned Electron zip (electron_caches extension); pre-populates ELECTRON_CACHE so the binary is never downloaded.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="electron_builder-extra_env"></a>extra_env |  Extra environment variables for electron-builder.   | <a href="https://bazel.build/rules/lib/core/dict">Dictionary: String -> String</a> | optional |  `{}`  |
| <a id="electron_builder-native_addons"></a>native_addons |  .node files or targets injected into the staged node_modules, valued by their npm package name.   | <a href="https://bazel.build/rules/lib/core/dict">Dictionary: Label -> String</a> | optional |  `{}`  |
| <a id="electron_builder-node_modules"></a>node_modules |  The linked node_modules target of the app.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="electron_builder-package_json"></a>package_json |  package.json (used for app metadata).   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="electron_builder-packaged_node_modules"></a>packaged_node_modules |  Extra npm package names force-shipped into the package node_modules (runtime requires the files matcher would drop).   | List of strings | optional |  `[]`  |
| <a id="electron_builder-renderer_bundle"></a>renderer_bundle |  Bundle staged at dist/<renderer_subdir>/ instead of the dist root.   | <a href="https://bazel.build/concepts/labels">Label</a> | optional |  `None`  |
| <a id="electron_builder-renderer_entrypoints"></a>renderer_entrypoints |  HTML entrypoints (renderer-root-relative) validated after staging.   | List of strings | optional |  `["index.html"]`  |
| <a id="electron_builder-renderer_subdir"></a>renderer_subdir |  dist/ subdirectory where the renderer bundle lands ('.' = dist root).   | String | optional |  `"renderer"`  |
| <a id="electron_builder-runner"></a>runner |  js_binary target wrapping the packager driver with the app's node_modules.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="electron_builder-scripts"></a>scripts |  electron-builder lifecycle scripts (afterpack, afterSign, afterAllArtifactBuild).   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="electron_builder-target"></a>target |  electron-builder target: deb, tar.gz, appimage, rpm, nsis, dmg, mas, etc.   | String | required |  |


<a id="node_addon"></a>

## node_addon

<pre>
load("@rules_electron//:defs.bzl", "node_addon")

node_addon(<a href="#node_addon-name">name</a>, <a href="#node_addon-srcs">srcs</a>, <a href="#node_addon-arch">arch</a>, <a href="#node_addon-defines">defines</a>, <a href="#node_addon-frameworks">frameworks</a>, <a href="#node_addon-includes">includes</a>, <a href="#node_addon-module_name">module_name</a>, <a href="#node_addon-node_headers">node_headers</a>,
           <a href="#node_addon-weak_frameworks">weak_frameworks</a>)
</pre>



**ATTRIBUTES**


| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="node_addon-name"></a>name |  A unique name for this target.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="node_addon-srcs"></a>srcs |  .cc/.mm sources of the addon.   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="node_addon-arch"></a>arch |  Target architecture: arm64 or x86_64.   | String | optional |  `"arm64"`  |
| <a id="node_addon-defines"></a>defines |  Extra -D defines (e.g. NAPI_DISABLE_CPP_EXCEPTIONS).   | List of strings | optional |  `[]`  |
| <a id="node_addon-frameworks"></a>frameworks |  macOS frameworks to link (-framework).   | List of strings | optional |  `[]`  |
| <a id="node_addon-includes"></a>includes |  Single header files whose dirname is added as -I (e.g. node-addon-api/napi.h).   | <a href="https://bazel.build/concepts/labels">List of labels</a> | optional |  `[]`  |
| <a id="node_addon-module_name"></a>module_name |  NODE_GYP_MODULE_NAME; must match the require() name in the addon sources.   | String | required |  |
| <a id="node_addon-node_headers"></a>node_headers |  node_api.h from the electron_caches node_headers repository; its dirname is the -I.   | <a href="https://bazel.build/concepts/labels">Label</a> | required |  |
| <a id="node_addon-weak_frameworks"></a>weak_frameworks |  macOS frameworks to weak-link (-weak_framework).   | List of strings | optional |  `[]`  |


<a id="electron_app"></a>

## electron_app

<pre>
load("@rules_electron//:defs.bzl", "electron_app")

electron_app(<a href="#electron_app-name">name</a>, <a href="#electron_app-node_modules">node_modules</a>, <a href="#electron_app-package_json">package_json</a>, <a href="#electron_app-electron_builder_config">electron_builder_config</a>, <a href="#electron_app-bundles">bundles</a>, <a href="#electron_app-renderer">renderer</a>,
             <a href="#electron_app-renderer_subdir">renderer_subdir</a>, <a href="#electron_app-renderer_entrypoints">renderer_entrypoints</a>, <a href="#electron_app-app_main">app_main</a>, <a href="#electron_app-runner_tools">runner_tools</a>, <a href="#electron_app-scripts">scripts</a>, <a href="#electron_app-resources">resources</a>, <a href="#electron_app-env">env</a>,
             <a href="#electron_app-targets">targets</a>, <a href="#electron_app-archs">archs</a>, <a href="#electron_app-electron_cache">electron_cache</a>, <a href="#electron_app-builder_tools">builder_tools</a>, <a href="#electron_app-packaged_node_modules">packaged_node_modules</a>, <a href="#electron_app-dev_args">dev_args</a>,
             <a href="#electron_app-dev_bundle_dest">dev_bundle_dest</a>, <a href="#electron_app-dev_server">dev_server</a>, <a href="#electron_app-dev_server_url">dev_server_url</a>, <a href="#electron_app-dev_server_env">dev_server_env</a>, <a href="#electron_app-native_addons">native_addons</a>,
             <a href="#electron_app-dev_native_addons">dev_native_addons</a>, <a href="#electron_app-visibility">visibility</a>, <a href="#electron_app-kwargs">**kwargs</a>)
</pre>

Creates all targets for an Electron application.

**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="electron_app-name"></a>name |  Base name, must end with '_app'.   |  none |
| <a id="electron_app-node_modules"></a>node_modules |  The npm_link_all_packages target of the app.   |  none |
| <a id="electron_app-package_json"></a>package_json |  Label of the app package.json.   |  none |
| <a id="electron_app-electron_builder_config"></a>electron_builder_config |  Label of the electron-builder.json config.   |  none |
| <a id="electron_app-bundles"></a>bundles |  Dict kind -> bundle output label staged into dist/ (contents merged; webpack bundles, vite outputs, or filegroups).   |  none |
| <a id="electron_app-renderer"></a>renderer |  Optional label staged at dist/<renderer_subdir>/ instead of the dist root (e.g. a vite output that owns its layout).   |  `None` |
| <a id="electron_app-renderer_subdir"></a>renderer_subdir |  dist/ subdirectory for the renderer ('renderer' by default, '.' to keep the renderer's own layout).   |  `"renderer"` |
| <a id="electron_app-renderer_entrypoints"></a>renderer_entrypoints |  HTML entrypoints (renderer-root-relative) validated after staging. Default: index.html.   |  `None` |
| <a id="electron_app-app_main"></a>app_main |  Main-process entry inside the package ('index.js' default; '.webpack/main' for forge layouts, 'electron/main.js' for plain-JS mains).   |  `"index.js"` |
| <a id="electron_app-runner_tools"></a>runner_tools |  npm packages the packager needs at runtime. Default: electron-builder + 7zip-bin (fuses-flipping apps add @electron/fuses); 7zip-bin is always appended (it extracts the packaging toolsets) and must be a dependency of the app.   |  `None` |
| <a id="electron_app-scripts"></a>scripts |  electron-builder lifecycle scripts (afterpack, afterSign, afterAllArtifactBuild); *.bazel.js variants are wired automatically.   |  `None` |
| <a id="electron_app-resources"></a>resources |  Additional resources staged preserving package-relative paths.   |  `None` |
| <a id="electron_app-env"></a>env |  Env vars for packaging and the dev target.   |  `None` |
| <a id="electron_app-targets"></a>targets |  electron-builder targets (e.g. tar.gz, appimage, deb, nsis, dmg, mas). Default: ['tar.gz']. A `linux:`, `mac:` or `win:` prefix picks the platform of a target valid on several of them (`mac:zip`; a bare `zip` is Windows). macOS archives (`mac:zip`, `mac:tar.gz`) package on any host and join <name>.package; dmg/pkg/mas need a macOS host.   |  `None` |
| <a id="electron_app-archs"></a>archs |  Architectures (default ['x64']).   |  `None` |
| <a id="electron_app-electron_cache"></a>electron_cache |  Repository name of the Electron zip cache from the electron_caches extension (e.g. "@electron_cache_v37_6_1", with the version derived from this app's package.json). Packaging never downloads the Electron binary when provided; the dev target requires it for the host platform.   |  `None` |
| <a id="electron_app-builder_tools"></a>builder_tools |  Repository name of the packaging toolset cache ("@electron_builder_tools", from the builder_tools extension). Required for appimage/dmg/nsis targets.   |  `None` |
| <a id="electron_app-packaged_node_modules"></a>packaged_node_modules |  Extra npm package names force-shipped into the package's node_modules (runtime requires the files matcher would drop, e.g. native-addon helpers).   |  `None` |
| <a id="electron_app-dev_args"></a>dev_args |  Extra args for the dev target (passed to electron).   |  `None` |
| <a id="electron_app-dev_bundle_dest"></a>dev_bundle_dest |  Stage directory the dev bundles merge into; "." is the asar-root layout apps whose electron-builder config remaps dist to the package root ship with.   |  `"dist"` |
| <a id="electron_app-dev_server"></a>dev_server |  Executable serving the renderer with HMR for the dev target (e.g. a rules_vite vite_run target). The dev target starts it, waits for dev_server_url and launches Electron with the URL exported as dev_server_env; the renderer bundle is not staged. Packaging is unaffected.   |  `None` |
| <a id="electron_app-dev_server_url"></a>dev_server_url |  URL the dev server answers on.   |  `"http://localhost:5173"` |
| <a id="electron_app-dev_server_env"></a>dev_server_env |  Environment variable carrying the URL into the main process, which must load it instead of the staged renderer.   |  `"VITE_DEV_SERVER_URL"` |
| <a id="electron_app-native_addons"></a>native_addons |  Dict key -> {npm package name: [addon files or targets]}. The key is the arch for macOS targets ("arm64") and "<platform>-<arch>" for the others ("windows-x64", "linux-arm64"), so a prebuilt Windows addon never reaches a macOS package.   |  `None` |
| <a id="electron_app-dev_native_addons"></a>dev_native_addons |  Dict {npm package name: [addon files or targets]} for the dev target, which runs on the host: e.g. host-built addons while native_addons holds cross-compiled ones per arch. Defaults to the native_addons entry of the host's platform and arch.   |  `None` |
| <a id="electron_app-visibility"></a>visibility |  Standard visibility (None = package default).   |  `None` |
| <a id="electron_app-kwargs"></a>kwargs |  Forwarded to the generated rules.   |  none |


<a id="electron_dev"></a>

## electron_dev

<pre>
load("@rules_electron//:defs.bzl", "electron_dev")

electron_dev(<a href="#electron_dev-name">name</a>, <a href="#electron_dev-bundles">bundles</a>, <a href="#electron_dev-package_json">package_json</a>, <a href="#electron_dev-electron_zip">electron_zip</a>, <a href="#electron_dev-node_modules">node_modules</a>, <a href="#electron_dev-native_addons">native_addons</a>,
             <a href="#electron_dev-packaged_node_modules">packaged_node_modules</a>, <a href="#electron_dev-bundle_dest">bundle_dest</a>, <a href="#electron_dev-renderer">renderer</a>, <a href="#electron_dev-renderer_subdir">renderer_subdir</a>, <a href="#electron_dev-app_main">app_main</a>, <a href="#electron_dev-dev_server">dev_server</a>,
             <a href="#electron_dev-dev_server_url">dev_server_url</a>, <a href="#electron_dev-dev_server_env">dev_server_env</a>, <a href="#electron_dev-env">env</a>, <a href="#electron_dev-tags">tags</a>, <a href="#electron_dev-visibility">visibility</a>, <a href="#electron_dev-kwargs">**kwargs</a>)
</pre>

Launches the Electron app in development mode (`bazel run`).

Stages bundles into an ephemeral dist/, extracts the pinned Electron zip
and executes it against the stage. Stdio is inherited; Ctrl+C reaches the
app. The stage is removed on exit.

With dev_server the renderer comes from that server instead of the stage:
the driver starts it, waits for dev_server_url to answer and exports it
to Electron as dev_server_env, so the main process loads the URL and the
server's HMR reaches the window.


**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="electron_dev-name"></a>name |  Target name.   |  none |
| <a id="electron_dev-bundles"></a>bundles |  Bundle outputs staged into dist/ (contents merged).   |  none |
| <a id="electron_dev-package_json"></a>package_json |  The app package.json (its main field selects the entry).   |  none |
| <a id="electron_dev-electron_zip"></a>electron_zip |  Pinned Electron zip for the host platform; pass a select() across the electron_caches targets.   |  `None` |
| <a id="electron_dev-node_modules"></a>node_modules |  Linked node_modules targets symlinked into the stage.   |  `[]` |
| <a id="electron_dev-native_addons"></a>native_addons |  .node files injected into the staged node_modules, keyed by package name.   |  `None` |
| <a id="electron_dev-packaged_node_modules"></a>packaged_node_modules |  npm package names copied as real dirs into the staged node_modules.   |  `None` |
| <a id="electron_dev-bundle_dest"></a>bundle_dest |  Stage directory the bundles merge into.   |  `"dist"` |
| <a id="electron_dev-renderer"></a>renderer |  Optional renderer bundle staged at dist/<renderer_subdir>/.   |  `None` |
| <a id="electron_dev-renderer_subdir"></a>renderer_subdir |  Stage subdirectory for the renderer bundle.   |  `"renderer"` |
| <a id="electron_dev-app_main"></a>app_main |  Entry point under dist/ (informational; package.json main governs).   |  `"index.js"` |
| <a id="electron_dev-dev_server"></a>dev_server |  Executable serving the renderer with HMR (e.g. a rules_vite vite_run target); the renderer is not staged.   |  `None` |
| <a id="electron_dev-dev_server_url"></a>dev_server_url |  URL the dev server answers on.   |  `"http://localhost:5173"` |
| <a id="electron_dev-dev_server_env"></a>dev_server_env |  Environment variable carrying the URL into the main process.   |  `"VITE_DEV_SERVER_URL"` |
| <a id="electron_dev-env"></a>env |  Extra environment variables for the app.   |  `{}` |
| <a id="electron_dev-tags"></a>tags |  Standard tags.   |  `[]` |
| <a id="electron_dev-visibility"></a>visibility |  Standard visibility (None = package default).   |  `None` |
| <a id="electron_dev-kwargs"></a>kwargs |  Forwarded to the rule.   |  none |


