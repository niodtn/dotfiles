{
  config,
  lib,
  ...
}: let
  cfg = config.programs.steam;
in {
  options = {
    programs.steam = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    services.ananicy = true;
    programs.gamescope = true;

    flake.aspects.nixos = {
      nixos = {pkgs, ...}: {
        environment.systemPackages = with pkgs; [
          adwsteamgtk
          vulkan-tools
        ];

        programs.steam = {
          enable = true;
          gamescopeSession.enable = true;

          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          extraCompatPackages = [pkgs.proton-ge-bin];
        };
      };

      homeManager = {pkgs, ...}: {
        home.packages = with pkgs; [
          protontricks
          amethyst-mod-manager
        ];
      };
    };
  };
}
