{
  config,
  lib,
  ...
}: let
  cfg = config.services.ananicy;
in {
  options = {
    services.ananicy = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    flake.aspects.nixos.nixos = {pkgs, ...}: {
      services.ananicy = {
        enable = true;
        package = pkgs.ananicy-cpp;
        rulesProvider = pkgs.ananicy-rules-cachyos;
      };
    };
  };
}
