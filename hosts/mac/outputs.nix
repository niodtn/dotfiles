inputs:
inputs.flake-parts.lib.mkFlake {inherit inputs;} {
  imports = [
    ../default.nix
    ./modules
    ./configuration.nix
  ];

  inputs = {
    nix-darwin = true;
    nix-homebrew = true;

    zen-browser-flake = true;
  };

  programs = {
    fish = true;
    starship = true;
    git = true;

    ghostty = true;
    zed-editor = true;
  };

  services = {
    openssh = true;
    tailscale = true;
  };

  flake.aspects.core.darwin = {config, ...}: {
    host.hostName = baseNameOf ./.;

    # stateVersion
    system.stateVersion = 7;
    home-manager.users.${config.host.userName}.home.stateVersion = "26.11";
  };
}
