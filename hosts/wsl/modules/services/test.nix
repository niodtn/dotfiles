{lib, ...}: {
  flake.aspects.nixos.nixos = {pkgs, ...}:{
    services.ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    
  };
}
