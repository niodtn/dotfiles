{lib, ...}: {
  config = {
    flake.aspects.nixos.nixos = lib.mkMerge [
      # Sound
      {
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
          jack.enable = true;
        };
        security.rtkit.enable = true;
      }

      # Fonts
      ({pkgs, ...}: {
        fonts = {
          packages = with pkgs; [
            pretendard
            noto-fonts-cjk-sans
            d2coding
          ];

          fontconfig = {
            enable = true;

            subpixel.lcdfilter = "default";
            subpixel.rgba = "rgb";
            hinting.enable = true;
            hinting.style = "slight";

            defaultFonts = {
              sansSerif = ["Pretendard" "Noto Sans CJK KR"];
              serif = ["Noto Serif CJK KR"];
              monospace = ["D2Coding"];
            };
          };
        };
      })
    ];
  };
}
