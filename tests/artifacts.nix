{ gha, gitlab }:
let
  job = {
    commands = [ "make" ];
    artifacts.upload = { name = "main"; paths = [ "out/" ]; };
    artifacts.uploads = [
      { name = "logs"; paths = [ "logs/" ]; retentionDays = 3; }
      { name = "report"; paths = [ "report.json" "out/" ]; retentionDays = 7; }
    ];
    artifacts.downloads = [ { name = "a"; } { name = "b"; path = "b/"; } ];
  };
  steps = (gha { jobs.build = job; }).jobs.build.steps;
in
{
  test-artifacts-github-steps = {
    expr = map (s: [ (s.uses or "run") (s."with".name or null) ]) steps;
    expected = [
      [ "actions/checkout@v7" null ]
      [ "actions/download-artifact@v8" "a" ]
      [ "actions/download-artifact@v8" "b" ]
      [ "run" null ]
      [ "actions/upload-artifact@v7" "main" ]
      [ "actions/upload-artifact@v7" "logs" ]
      [ "actions/upload-artifact@v7" "report" ]
    ];
  };

  test-artifacts-github-download-path = {
    expr = (builtins.elemAt steps 2)."with";
    expected = { name = "b"; path = "b/"; };
  };

  test-artifacts-gitlab-union = {
    expr = (gitlab { jobs.build = job; }).build.artifacts;
    expected = { paths = [ "out/" "logs/" "report.json" ]; expire_in = "7 days"; };
  };

  test-artifacts-unset-is-noop = {
    expr = (gha { jobs.build.commands = [ "make" ]; }).jobs.build.steps;
    expected = [ { uses = "actions/checkout@v7"; } { run = "make"; } ];
  };
}
