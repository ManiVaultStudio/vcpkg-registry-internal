# vcpkg-registry-internal

Custom vcpkg registry for ManiVaultStudio internal components — the core framework and plugins.

## Ports

| Port | Version | Description |
|------|---------|-------------|
| `mv-core` | 1.4.3 | ManiVaultStudio core: public library and CMake package for plugin development |

## Configuration

In order to pick up the internal ports, each project's `vcpkg-configuration.json` must reference this registry alongside the external registry. A template is provided in [`vcpkg-configuration.json.in`](vcpkg-configuration.json.in); substitute the `@MV_REGISTRY_INTERNAL_BASELINE@` and `@MV_REGISTRY_EXTERNAL_BASELINE@` placeholders with the desired commit SHAs.

Example `vcpkg-configuration.json`:

```json
{
  "default-registry": {
    "kind": "git",
    "repository": "https://github.com/microsoft/vcpkg",
    "baseline": "<vcpkg-baseline-sha>"
  },
  "registries": [
    {
      "kind": "git",
      "repository": "https://github.com/ManiVaultStudio/vcpkg-registry-internal",
      "baseline": "<this-registry-commit-sha>",
      "packages": ["mv-core"]
    },
    {
      "kind": "git",
      "repository": "https://github.com/ManiVaultStudio/vcpkg-registry-external",
      "baseline": "<external-registry-commit-sha>",
      "packages": ["biovault-bfloat16", "hdilib", "kompute", "qt", "vtk"]
    }
  ]
}
```

In practice, developers using the DevBundle system do not need to configure this manually — from DevBundle version 2 the `vcpkg-configuration.json` file is automatically injected by the `DevBundle use` sub-command.

## Using `mv-core` in a plugin's `vcpkg.json`

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "dependencies": [
    { "name": "mv-core" },
    { "name": "qt", "features": ["target-desktop"] }
  ]
}
```

In the plugin's `CMakeLists.txt`:

```cmake
find_package(ManiVault COMPONENTS Core PointData CONFIG REQUIRED)

target_include_directories(MyPlugin PRIVATE "${ManiVault_INCLUDE_DIR}")
target_link_libraries(MyPlugin PRIVATE ManiVault::Core ManiVault::PointData)
```

## Adding a new version

1. Update the port files in `ports/<port-name>/`.
2. Update the version in `ports/<port-name>/vcpkg.json`.
3. Compute the git-tree SHA for the port directory:
   ```bash
   git add ports/<port-name>/
   git write-tree --prefix=ports/<port-name>/
   ```
4. Prepend the new version entry to `versions/<first-letter>-/<port-name>.json` (newest first).
5. Update `versions/baseline.json` with the new baseline version.
6. Commit and push — the new commit SHA becomes the registry baseline for consumers.

## Adding a new port

Follow the [vcpkg custom registries documentation](https://learn.microsoft.com/en-us/vcpkg/maintainers/registries). Use the existing `ports/mv-core/` as a reference.
