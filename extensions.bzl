"""Module extensions for the hermetic Electron caches and packaging toolsets.

    builder_tools = use_extension("@rules_electron//:extensions.bzl", "builder_tools")
    builder_tools.builder()
    use_repo(builder_tools, "electron_builder_tools")

    caches = use_extension("@rules_electron//:extensions.bzl", "electron_caches")
    caches.cache(
        package_json = "//:package.json",
        platforms = {"linux": ["x64"], "macos": ["arm64"]},
    )
    use_repo(caches, "electron_cache_v37_6_1")
"""

load("//private:caches.bzl", _electron_caches = "electron_caches", _node_headers = "node_headers")
load("//private:tools.bzl", _builder_tools = "builder_tools", _rcodesign_tools = "rcodesign_tools")

builder_tools = _builder_tools
electron_caches = _electron_caches
node_headers = _node_headers
rcodesign_tools = _rcodesign_tools
