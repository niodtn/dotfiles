{
  config,
  lib,
  ...
}: let
  cfg = config.nixos.docker.nocodb;
in {
  options = {
    nixos.docker.nocodb = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg {
    nixos.docker.enable = true;

    flake.aspects.nixos.nixos = lib.mkMerge [
      ({...}: let
        port = 8080;
      in {
        virtualisation.oci-containers.containers."nocodb" = {
          image = "docker.io/nocodb/nocodb:latest";
          ports = ["${toString port}:${toString port}"];
          autoStart = true;

          environment = {
            TZ = "Asia/Seoul";
            NC_AUTH_JWT_SECRET = "test";
          };
        };
      })

      # Mount
      ({config, ...}: let
        baseDir = "/home/${config.host.userName}/nocodb";
      in {
        systemd.tmpfiles.rules = ["d ${baseDir} 0755 ${config.host.userName} users -"];

        virtualisation.oci-containers.containers."nocodb" = {
          volumes = ["${baseDir}:/usr/app/data"];
        };
      })
    ];
  };
}
