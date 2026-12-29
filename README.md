# chadac-me/first-ci-kit

[terlar/first-ci-kit](https://github.com/terlar/first-ci-kit) with extra modules. The flake re-exports
upstream's outputs, pinned in `flake.lock`, and adds `./modules` to every pipeline through
`first-ci-kit.pipelineDefaults`. To use it, point your `first-ci-kit` input at
`github:chadac-me/first-ci-kit`.

| Module | Options | Status |
|---|---|---|
| `artifacts` | `jobs.<n>.artifacts.uploads`, `jobs.<n>.artifacts.downloads` | to upstream |

Each module is meant to go upstream as its own PR. Once one merges, we bump the input and delete our copy.

Tests: `nix eval .#tests.first-ci-kit-extensions` (prints `true`), run by CI on every PR.
