{
  lib,
  config,
  ...
}: {
  config = lib.mkIf config.nixos.wayland.plasma {
    flake.aspects.nixos.homeManager = {
      programs.plasma = {
        workspace.wallpaper = "/home/niodtn/Pictures/Wallpapers/Palette 08.jpg";

        input.mice = [
          {
            accelerationProfile = "none";

            # /proc/bus/input/devices
            vendorId = "3554";
            productId = "f503";
            name = "Compx VGN Mouse 2.4G Receiver";
          }
        ];
      };
    };
  };
}
