{
  config,
  lib,
  ...
}: let
  cfg = config.nixos.docker.enable;
in {
  options = {
    nixos.docker.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    flake.aspects.nixos.nixos = {config, ...}: {
      users.users.${config.host.userName}.extraGroups = ["podman"];

      virtualisation = {
        oci-containers.backend = "podman";
        podman = {
          enable = true;
          dockerCompat = true;

          defaultNetwork.settings.dns_enabled = true;
        };
      };
    };
  };
}
