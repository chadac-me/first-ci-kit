{ lib, inputs, ... }:
{
  imports = [ ./ci.nix ];

  systems = [
    "aarch64-linux"
    "x86_64-linux"
  ];

  flake.tests.first-ci-kit-extensions = import ../tests {
    inherit lib;
    inherit (inputs) upstream;
  };

  perSystem =
    { config, pkgs, ... }:
    {
      # Generated workflows as readable YAML, for .github/workflows.
      packages.ci-workflows = pkgs.runCommand "ci-workflows" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
        mkdir $out
        for f in ${config.legacyPackages.ci-pipelines-github-actions}/*.yml; do
          yq --prettyPrint --output-format yaml "$f" > $out/$(basename "$f")
        done
      '';

      checks.ci-workflows-up-to-date = pkgs.runCommand "ci-workflows-up-to-date" { } ''
        diff -u ${../.github/workflows/ci.yml} ${config.packages.ci-workflows}/ci.yml
        touch $out
      '';
    };
}
