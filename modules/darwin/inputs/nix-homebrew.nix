{
  lib,
  config,
  inputs,
  ...
}: {
  options = {
    inputs.nix-homebrew = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf config.inputs.nix-homebrew {
    flake-file.inputs = {
      nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    };

    flake.aspects.core.darwin = {config, ...}: {
      imports = [inputs.nix-homebrew.darwinModules.nix-homebrew];

      homebrew = {
        enable = true;
        onActivation = {
          upgrade = true;
          autoUpdate = true;

          cleanup = "zap";
        };
        brews = ["mas"];
      };

      nix-homebrew = {
        enable = true;
        user = config.host.userName;
        # enableRosetta = true;
        autoMigrate = true;
      };
    };
  };
}
