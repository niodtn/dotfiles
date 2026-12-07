{
  lib,
  config,
  ...
}: let
  cfg = config.services.tailscale;
  homebrewEnabled = config.inputs.nix-homebrew;
in {
  options = {
    services.tailscale = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    flake.aspects.core = {
      nixos = {
        services.tailscale.enable = true;
        networking.firewall.trustedInterfaces = ["tailscale0"];
      };

      darwin =
        if homebrewEnabled
        then {pkgs, ...}: {environment.systemPackages = [pkgs.tailscale-gui];}
        else {homebrew.casks = ["tailscale-app"];};
    };
  };
}
