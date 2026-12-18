"""Hermetic Electron caches derived from the app's own package.json.

electron_caches: one repository per declared app, with the Electron zips for
the version the APP's package.json declares (dependencies or
devDependencies), the same source electron-builder reads, and checksums
taken from that release's SHASUMS256.txt, the same trust model as
electron's own installer. No manual version or checksum tables: bump the
electron devDependency and the cache follows.

For stricter pinning (air-gapped, mirrored): each tag accepts `mirror`
(URL prefixes tried first) and `shasums_sha256` (the checksum OF the
SHASUMS256.txt file itself).

node_headers: the Node headers tarballs for compiling N-API addons against
a given Electron release line (published at electronjs.org/headers).

builder_tools: the packaging toolsets electron-builder downloads on demand
(AppImage, WinCodeSign, NSIS, dmgbuild), pre-pinned so packaging runs with
the network blocked. Sources: electron-userland/electron-builder-binaries
releases; the dmgbuild sha256s are the ones embedded in electron-builder's
own dmgUtil.ts.
"""

def _is_exact_version(spec):
    core, _, prerelease = spec.partition("-")
    parts = core.split(".")
    if len(parts) != 3:
        return False
    for part in parts:
        if not part or not part.isdigit():
            return False
    if "-" in spec and not prerelease:
        return False
    for char in prerelease.elems():
        if not (char.isalnum() or char in ".-"):
            return False
    return True

def _read_electron_version(package_json_content, package_json_label):
    content = json.decode(package_json_content)
    for section in ("dependencies", "devDependencies"):
        deps = content.get(section, {})
        if "electron" in deps:
            spec = deps["electron"].strip()
            version = spec.removeprefix("v").removeprefix("=")
            if not _is_exact_version(version):
                fail(
                    "electron_caches: %s declares \"electron\": \"%s\", which is not an exact version.\n" % (
                        package_json_label,
                        spec,
                    ) +
                    "The cache is keyed by the version electron-builder packages, so pin it exactly,\n" +
                    'e.g. "electron": "37.6.1" (no ranges, tags, catalog: or workspace: specs).',
                )
            return version
    fail(
        "electron_caches: no 'electron' dependency found in %s.\n" % package_json_label +
        'Add "electron": "<version>" to dependencies or devDependencies, then declare in MODULE.bazel:\n' +
        '  caches = use_extension("@rules_electron//:extensions.bzl", "electron_caches")\n' +
        '  caches.cache(package_json = "//:package.json", platforms = {"linux": ["x64"], "macos": ["arm64"]})\n' +
        '  use_repo(caches, "electron_cache_v<major>_<minor>_<patch>")',
    )

def _electron_cache_repo_impl(rctx):
    version = rctx.attr.version
    base = "%s/v%s" % (rctx.attr.mirror.rstrip("/"), version)

    shasums_name = "SHASUMS256.txt"
    shasums_kwargs = {"sha256": rctx.attr.shasums_sha256} if rctx.attr.shasums_sha256 else {}
    rctx.download(
        url = base + "/" + shasums_name,
        output = shasums_name,
        **shasums_kwargs
    )

    build_lines = ["exports_files(glob([\"*.zip\"]))"]
    for platform, archs in sorted(rctx.attr.platforms.items()):
        asset_platform = {"macos": "darwin", "windows": "win32"}.get(platform, platform)
        for arch in archs:
            filename = "electron-v%s-%s-%s.zip" % (version, asset_platform, arch)
            sha = _shasum_for(rctx.read(shasums_name), filename)
            rctx.download(
                url = base + "/" + filename,
                sha256 = sha,
                output = filename,
            )
            build_lines.extend([
                "filegroup(",
                "    name = \"zip_%s_%s\"," % (platform, arch),
                "    srcs = [\"%s\"]," % filename,
                "    visibility = [\"//visibility:public\"],",
                ")",
            ])
    rctx.file("BUILD.bazel", "\n".join(build_lines) + "\n")

_electron_cache_repo = repository_rule(
    implementation = _electron_cache_repo_impl,
    attrs = {
        "mirror": attr.string(
            default = "https://github.com/electron/electron/releases/download",
            doc = "Base URL serving /v<version>/<file> (SHASUMS256.txt and zips).",
        ),
        "platforms": attr.string_list_dict(
            mandatory = True,
            doc = "electron_app platform -> arch list, e.g. " +
                  "{\"linux\": [\"x64\"], \"macos\": [\"arm64\"]}.",
        ),
        "shasums_sha256": attr.string(
            doc = "Optional checksum of SHASUMS256.txt itself, for fully " +
                  "pinned setups.",
        ),
        "version": attr.string(mandatory = True),
    },
)

def _shasum_for(shasums_content, filename):
    for line in shasums_content.splitlines():
        line = line.strip()
        sep = line.find(" ")
        target = line[sep:].strip().lstrip("*")
        if target == filename:
            return line[:sep]
    fail(
        "electron_caches: %s not found in SHASUMS256.txt.\n" % filename +
        "Verify the electron version in package.json and your platforms map in MODULE.bazel, e.g.:\n" +
        '  caches = use_extension("@rules_electron//:extensions.bzl", "electron_caches")\n' +
        '  caches.cache(package_json = "//:package.json", platforms = {"linux": ["x64"], "macos": ["arm64"]})',
    )

def _electron_caches_impl(module_ctx):
    caches = {}
    for mod in module_ctx.modules:
        for tag in mod.tags.cache:
            version = _read_electron_version(
                module_ctx.read(module_ctx.path(tag.package_json)),
                tag.package_json,
            )
            cache = caches.setdefault(version, {
                "mirror": tag.mirror,
                "package_json": tag.package_json,
                "platforms": {},
                "shasums_sha256": tag.shasums_sha256,
            })
            for attr_name in ("mirror", "shasums_sha256"):
                if getattr(tag, attr_name) != cache[attr_name]:
                    fail(
                        "electron_caches: Electron %s is declared by %s and %s with different %s (%r vs %r).\n" % (
                            version,
                            cache["package_json"],
                            tag.package_json,
                            attr_name,
                            cache[attr_name],
                            getattr(tag, attr_name),
                        ) +
                        "Give every caches.cache() tag of the same Electron version the same %s." % attr_name,
                    )
            for platform, archs in tag.platforms.items():
                merged = cache["platforms"].setdefault(platform, [])
                for arch in archs:
                    if arch not in merged:
                        merged.append(arch)

    for version, cache in caches.items():
        _electron_cache_repo(
            name = "electron_cache_v" + version.replace(".", "_"),
            platforms = cache["platforms"],
            version = version,
            mirror = cache["mirror"],
            shasums_sha256 = cache["shasums_sha256"],
        )

electron_caches = module_extension(
    implementation = _electron_caches_impl,
    tag_classes = {
        "cache": tag_class(
            attrs = {
                "mirror": attr.string(
                    default = "https://github.com/electron/electron/releases/download",
                    doc = "Base URL serving /v<version>/<file>.",
                ),
                "package_json": attr.label(
                    mandatory = True,
                    doc = "The app package.json; its electron dependency, pinned " +
                          "to an exact version, drives the cache.",
                ),
                "platforms": attr.string_list_dict(
                    mandatory = True,
                    doc = "electron_app platform -> arch list, e.g. " +
                          "{\"linux\": [\"x64\"], \"macos\": [\"arm64\"]}.",
                ),
                "shasums_sha256": attr.string(
                    doc = "Optional checksum of SHASUMS256.txt itself.",
                ),
            },
        ),
    },
)

_CC_LIBRARY_BZL = str(Label("@rules_cc//cc:cc_library.bzl"))

_HEADERS_SHAS = {
    "29.3.0": "25a44510bd7de8b085b1bccdc353d0745b76ae49b26f0760a5518ddb1e95bbea",
    "37.6.1": "9436cc46b45139cba2bc785776abd9884bc927ee43140a387c6574242d7ff05b",
}

def _node_headers_impl(rctx):
    sha = rctx.attr.sha256 or _HEADERS_SHAS.get(rctx.attr.version)
    if not sha:
        fail(
            "node_headers: no sha256 for Electron %s (built-in versions: %s).\n" % (
                rctx.attr.version,
                ", ".join(sorted(_HEADERS_SHAS.keys())),
            ) +
            "Pass the SHA-256 of node-v%s-headers.tar.gz in MODULE.bazel:\n" % rctx.attr.version +
            '  node_headers = use_repo_rule("@rules_electron//:extensions.bzl", "node_headers")\n' +
            '  node_headers(name = "electron_node_headers", version = "%s", sha256 = "<sha256>")' % rctx.attr.version,
        )
    rctx.download_and_extract(
        url = "https://electronjs.org/headers/v%s/node-v%s-headers.tar.gz" % (rctx.attr.version, rctx.attr.version),
        sha256 = sha,
        strip_prefix = "node_headers",
    )
    rctx.file(
        "BUILD.bazel",
        "\n".join([
            "load(\"%s\", \"cc_library\")" % _CC_LIBRARY_BZL,
            "",
            "filegroup(",
            "    name = \"node_api_h\",",
            "    srcs = [\"include/node/node_api.h\"],",
            "    visibility = [\"//visibility:public\"],",
            ")",
            "",
            "cc_library(",
            "    name = \"node_api\",",
            "    hdrs = glob([\"include/node/**/*.h\"]),",
            "    includes = [\"include/node\"],",
            "    visibility = [\"//visibility:public\"],",
            ")",
            "",
        ]),
    )

node_headers = repository_rule(
    implementation = _node_headers_impl,
    attrs = {
        "sha256": attr.string(
            doc = "SHA-256 of node-v<version>-headers.tar.gz. Optional for " +
                  "the versions rules_electron pins itself.",
        ),
        "version": attr.string(
            mandatory = True,
            doc = "Electron version; the headers line up with its embedded Node.",
        ),
    },
)
