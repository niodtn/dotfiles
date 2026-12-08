{
  config,
  lib,
  ...
}: let
  homebrewEnabled = config.inputs.nix-homebrew;
in {
  config = lib.mkIf homebrewEnabled {
    flake.aspects.core.darwin = {
      homebrew.casks = ["vorssaint"];
    };
  };
}
