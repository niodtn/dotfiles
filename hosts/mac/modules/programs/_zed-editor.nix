{
  config,
  lib,
  ...
}: let
  cfg = config.programs.zed-editor;
  hombrewEnabled = config.inputs.nix-homebrew;
in {
  config = lib.mkIf (cfg && hombrewEnabled) {
    flake.aspects.core = {
      homeManager = {programs.zed-editor.package = null;};
      darwin = {homebrew.casks = ["zed"];};
    };
  };
}
