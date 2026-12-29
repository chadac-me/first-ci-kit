{
  description = "terlar/first-ci-kit plus extension modules, upstreamed piece by piece";

  inputs.upstream.url = "github:terlar/first-ci-kit";

  outputs =
    { self, upstream, ... }:
    let
      inherit (upstream.inputs.flake-parts.inputs.nixpkgs-lib) lib;
    in
    upstream
    // {
      flakeModules = upstream.flakeModules // {
        default = {
          imports = [ upstream.flakeModules.default ];
          first-ci-kit.pipelineDefaults = ./modules;
        };
      };
      flakeModule = self.flakeModules.default;
      tests = (upstream.tests or { }) // {
        first-ci-kit-extensions = import ./tests { inherit lib upstream; };
      };
    };
}
