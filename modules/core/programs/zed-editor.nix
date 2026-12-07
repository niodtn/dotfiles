{
  config,
  lib,
  ...
}: let
  cfg = config.programs.zed-editor;
in {
  options = {
    programs.zed-editor = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    flake.aspects.core.homeManager = lib.mkMerge [
      # Base
      {
        programs.zed-editor = {
          enable = true;

          userSettings = {
            format_on_save = "on";
            base_keymap = "VSCode";
            disable_ai = true;
            session.trust_all_worktrees = true;

            title_bar = {
              show_sign_in = false;
              show_user_picture = false;
              show_onboarding_banner = false;
            };

            git.inline_blame.show_commit_summary = true;
            project_panel.dock = "left";
          };
        };
      }

      # Nix
      ({pkgs, ...}: {
        home.packages = [
          pkgs.nixd
          pkgs.nil
          pkgs.alejandra
        ];

        programs.zed-editor = {
          extensions = ["nix"];

          userSettings = {
            lsp.nil.settings = {
              formatting.command = ["alejandra"];
              diagnostics.ignored = ["unused_binding"];
            };
          };
        };
      })

      # Python
      {
        programs.zed-editor = {
          userSettings = {
            lsp.ruff = {
              initialization_options.settings.lineLength = 120;
            };
          };
        };
      }
    ];
  };
}
