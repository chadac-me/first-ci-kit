# Pure-eval tests of our modules on upstream's pipeline module.
{ lib, upstream }:
let
  eval =
    modules:
    (lib.evalModules {
      modules = [
        "${upstream}/module"
        ../modules
        {
          github-actions.actionRegistry = lib.mapAttrs (_: lib.mkOverride 900) {
            checkout = "actions/checkout@v7";
            upload-artifact = "actions/upload-artifact@v7";
            download-artifact = "actions/download-artifact@v8";
          };
        }
      ]
      ++ lib.toList modules;
    }).config;
  gha = m: (eval m).github-actions.settings;
  gitlab = m: (eval m).gitlab-ci.settings;

  tests = lib.mergeAttrsList (
    map (f: import f { inherit gha gitlab; }) [ ./artifacts.nix ]
  );
  failures = lib.runTests tests;
in
lib.assertMsg (failures == [ ]) (lib.generators.toPretty { } failures)
