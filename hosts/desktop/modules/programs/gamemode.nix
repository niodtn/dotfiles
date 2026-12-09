{
  config,
  lib,
  ...
}: let
  cfg = config.programs.gamemode;
in {
  options = {
    programs.gamemode = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    flake.aspects.nixos.nixos = {config, ...}: {
      programs.gamemode.enable = true;
      users.users.${config.host.userName}.extraGroups = ["gamemode"];
    };
  };
}
