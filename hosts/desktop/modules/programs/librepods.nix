{
  lib,
  config,
  ...
}: let
  cfg = config.programs.librepods;
in {
  options = {
    programs.librepods = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    hardware.bluetooth = true;

    flake.aspects.nixos.nixos = {config, ...}: {
      programs.librepods.enable = true;

      services.pipewire.wireplumber.enable = true;
      users.users.${config.host.userName}.extraGroups = ["librepods"];
    };
  };
}
