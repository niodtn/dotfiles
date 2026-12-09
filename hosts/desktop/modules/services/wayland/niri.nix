{
  lib,
  config,
  ...
}: {
  config = lib.mkIf config.nixos.wayland.niri {
    flake.aspects.nixos.homeManager = {
      wayland.windowManager.niri.settings = lib.mkMerge [
        {
          _children = [
            {
              window-rule._children = [
                {match._props = {app-id = "r\"steam\"";};}
                {open-maximized = true;}
                {open-floating = false;}
              ];
            }

            {
              window-rule._children = [
                {match._props = {app-id = "r\"cs2\"";};}
                {open-fullscreen = true;}
                {open-floating = true;}
                # {variable-refresh-rate = true;}
                # {allow-tearing = {};}
              ];
            }
          ];
        }
      ];
    };
  };
}
