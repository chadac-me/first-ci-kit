{
  description = "terlar/first-ci-kit plus extension modules, upstreamed piece by piece";

  inputs = {
    upstream.url = "github:terlar/first-ci-kit";
    flake-parts.follows = "upstream/flake-parts";
  };

  outputs =
    inputs@{ self, upstream, ... }:
    let
      flakeModules = upstream.flakeModules // {
        default = {
          imports = [ upstream.flakeModules.default ];
          first-ci-kit.pipelineDefaults = ./modules;
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ ];

      imports = [
        inputs.flake-parts.flakeModules.partitions
        flakeModules.default
      ];

      partitionedAttrs = {
        packages = "dev";
        legacyPackages = "dev";
        checks = "dev";
        tests = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module.imports = [ ./dev/flake-module.nix ];
      };

      flake = {
        inherit flakeModules;
        inherit (upstream) templates;
        flakeModule = self.flakeModules.default;
      };
    };
}
