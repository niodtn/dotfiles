{
  config,
  lib,
  ...
}: let
  cfg = config.programs.ghostty;
  homebrewEnabled = config.inputs.nix-homebrew;
in {
  options.programs.ghostty = lib.mkOption {
    type = lib.types.bool;
    default = false;
  };

  config = lib.mkIf cfg {
    inputs.home-manager = true;

    flake.aspects.core = {
      homeManager = {
        programs.ghostty = {
          enable = true;
        };
      };

      nixos = {config, ...}: {
        home-manager.users.${config.host.userName} = {
          programs.ghostty = {
            systemd.enable = true;
          };
        };
      };

      darwin = lib.mkMerge [
        ({
          config,
          pkgs,
          ...
        }: {
          home-manager.users.${config.host.userName} = {
            programs.ghostty = {
              package = pkgs.ghostty-bin;
              settings = {
                macos-titlebar-style = "tabs";
                macos-option-as-alt = true;
                macos-icon = "blueprint";
                macos-secure-input-indication = false;

                background = "000000";
                foreground = "ffffff";
                window-padding-x = 25;
                window-padding-balance = true;
              };
            };
          };
        })

        (lib.mkIf homebrewEnabled ({config, ...}: {
          homebrew.casks = ["ghostty"];
          home-manager.users.${config.host.userName}.programs.ghostty.package = lib.mkForce null;
        }))
      ];
    };
  };
}
