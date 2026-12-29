# Several artifact uploads and downloads per job.
{ lib, config, ... }:
let
  inherit (lib) types;
  pipeline = config;

  uploadType = types.submodule {
    options = {
      name = lib.mkOption {
        type = types.str;
        description = "Artifact name.";
      };
      paths = lib.mkOption {
        type = types.listOf types.str;
        description = "Paths to include in the artifact.";
      };
      retentionDays = lib.mkOption {
        type = types.nullOr types.int;
        default = null;
        description = "Retention in days; GitLab uses the longest across a job's uploads.";
      };
    };
  };

  downloadType = types.submodule {
    options = {
      name = lib.mkOption {
        type = types.str;
        description = "Name of the artifact to download.";
      };
      path = lib.mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Destination path. Defaults to the workspace root.";
      };
    };
  };

  jobModule =
    { config, ... }:
    let
      inherit (config.artifacts) uploads downloads;
      registry = pipeline.github-actions.actionRegistry;
      retentions = lib.filter (d: d != null) (map (u: u.retentionDays) uploads);
    in
    {
      options.artifacts = lib.mkOption {
        type = types.submodule {
          options = {
            uploads = lib.mkOption {
              type = types.listOf uploadType;
              default = [ ];
              description = ''
                Artifacts to upload after the job. GitHub Actions gets one step each; GitLab CI
                has one artifact per job, so it gets the union of their paths and `upload`'s.
              '';
            };
            downloads = lib.mkOption {
              type = types.listOf downloadType;
              default = [ ];
              description = ''
                Artifacts to download before the job. GitHub Actions only: GitLab CI fetches
                artifacts of `needs` jobs itself.
              '';
            };
          };
        };
      };

      config = lib.mkMerge [
        (lib.mkIf (downloads != [ ]) {
          github-actions.steps = lib.mkOrder 600 (
            map (d: {
              uses = registry.download-artifact;
              "with" = { inherit (d) name; } // lib.optionalAttrs (d.path != null) { inherit (d) path; };
            }) downloads
          );
        })
        (lib.mkIf (uploads != [ ]) {
          github-actions.steps = lib.mkOrder 1601 (
            map (u: {
              uses = registry.upload-artifact;
              "with" = {
                inherit (u) name;
                path = lib.concatStringsSep "\n" u.paths;
              }
              // lib.optionalAttrs (u.retentionDays != null) { retention-days = u.retentionDays; };
            }) uploads
          );
          gitlab-ci.artifacts = {
            paths = lib.unique (
              lib.optionals (config.artifacts.upload != null) config.artifacts.upload.paths
              ++ lib.concatMap (u: u.paths) uploads
            );
          }
          // lib.optionalAttrs (retentions != [ ]) {
            expire_in = "${toString (lib.foldl' lib.max 0 retentions)} days";
          };
        })
      ];
    };
in
{
  options.jobs = lib.mkOption {
    type = types.lazyAttrsOf (types.submoduleWith { modules = [ jobModule ]; });
  };
}
