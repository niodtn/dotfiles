{
  config,
  lib,
  ...
}: let
  cfg = config.nixos.docker.szurubooru;
in {
  options = {
    nixos.docker.szurubooru = lib.mkOption {
      type = lib.types.either lib.types.bool lib.types.port;
      default = false;
    };
  };

  config = lib.mkIf (cfg != false) {
    nixos.docker.enable = true;

    flake.aspects.nixos.nixos = lib.mkMerge [
      # Port
      ({...}: let
        port =
          if builtins.isInt cfg
          then cfg
          else 8080;
      in {
        virtualisation.oci-containers.containers = {
          booru-client.ports = ["${toString port}:80"];
        };
      })

      # Mount
      ({config, ...}: let
        baseDir = "/home/${config.host.userName}/szurubooru";
      in {
        virtualisation.oci-containers.containers = {
          booru.volumes = ["${baseDir}/data:/data"];
          booru-db.volumes = ["${baseDir}/db:/var/lib/postgresql/data"];
          booru-client.volumes = ["${baseDir}/data:/data"];
        };

        systemd.tmpfiles.rules = [
          "d ${baseDir} 0755 ${config.host.userName} users -"
          "d ${baseDir}/data 0777 ${config.host.userName} users -"
          "d ${baseDir}/data/temporary-uploads 0777 ${config.host.userName} users -"
          "d ${baseDir}/db 0755 ${config.host.userName} users -"
        ];
      })

      ({pkgs, ...}: {
        virtualisation.oci-containers.containers = {
          booru = {
            image = "docker.io/szurubooru/server:latest";
            autoStart = true;

            dependsOn = ["booru-db"];
            extraOptions = ["--network=szuru-net"];

            environment = {
              POSTGRES_HOST = "booru-db";
              POSTGRES_USER = "szuru";
              POSTGRES_PASSWORD = "szurupassword";
              POSTGRES_DB = "szuru";
              THREADS = "4";
            };
          };

          booru-db = {
            image = "docker.io/library/postgres:16-alpine";
            autoStart = true;

            extraOptions = ["--network=szuru-net"];

            environment = {
              POSTGRES_USER = "szuru";
              POSTGRES_PASSWORD = "szurupassword";
              POSTGRES_DB = "szuru";
            };
          };

          booru-client = {
            image = "docker.io/szurubooru/client:latest";
            autoStart = true;

            dependsOn = ["booru"];
            extraOptions = ["--network=szuru-net"];

            environment = {
              BACKEND_HOST = "booru";
            };
          };
        };

        systemd.services.create-szuru-network = {
          serviceConfig.Type = "oneshot";
          wantedBy = [
            "podman-booru-db.service"
            "podman-booru.service"
            "podman-booru-client.service"
          ];
          before = [
            "podman-booru-db.service"
            "podman-booru.service"
            "podman-booru-client.service"
          ];
          script = ''
            ${pkgs.podman}/bin/podman network exists szuru-net || ${pkgs.podman}/bin/podman network create szuru-net
          '';
        };
      })
    ];
  };
}
