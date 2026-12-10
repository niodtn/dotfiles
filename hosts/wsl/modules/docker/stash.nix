{lib, ...}: {
  nixos.docker.enable = true;

  flake.aspects.docker.nixos = lib.mkMerge [
    ({...}: let
      stashPort = 9999;
    in {
      virtualisation.oci-containers.containers."stash" = {
        image = "docker.io/stashapp/stash";
        ports = ["${toString stashPort}:${toString stashPort}"];
        autoStart = true;

        environment = {
          STASH_PORT = toString stashPort;
        };

        extraOptions = [
          "--log-driver=json-file"
          "--log-opt=max-file=10"
          "--log-opt=max-size=2m"
        ];
      };
    })

    # Mount
    ({config, ...}: let
      baseDir = "/home/${config.host.userName}/stash";
    in {
      systemd.tmpfiles.rules = [
        "d ${baseDir} 0755 ${config.host.userName} users -"
        "d ${baseDir}/config 0755 ${config.host.userName} users -"
        "d ${baseDir}/data 0755 ${config.host.userName} users -"
        "d ${baseDir}/metadata 0755 ${config.host.userName} users -"
      ];

      virtualisation.oci-containers.containers."stash" = {
        volumes = [
          "${baseDir}/config:/root/.stash"
          "${baseDir}/data:/data"
          "${baseDir}/metadata:/metadata"
        ];

        environment = {
          STASH_STASH = "/data/";
          STASH_GENERATED = "/generated/";
          STASH_METADATA = "/metadata/";
          STASH_CACHE = "/cache/";
        };
      };
    })
  ];
}
