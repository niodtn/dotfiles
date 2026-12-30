{lib, ...}: {
  nixos.docker.enable = true;

  flake.aspects.nixos.nixos = lib.mkMerge [
    ({...}: let
      stashPort = 9999;
    in {
      virtualisation.oci-containers.containers."stash" = {
        image = "docker.io/stashapp/stash:latest";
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
      baseDir = "/srv/stash";
    in {
      systemd.tmpfiles.rules = [
        "d ${baseDir} 0755 ${config.host.userName} users -"
        "z ${baseDir} 0755 ${config.host.userName} users -"
        "d ${baseDir}/config 0770 ${config.host.userName} users -"
        "z ${baseDir}/config 0770 ${config.host.userName} users -"
        "d ${baseDir}/data 2755 ${config.host.userName} users -"
        "z ${baseDir}/data 2755 ${config.host.userName} users -"
        "d ${baseDir}/metadata 2770 ${config.host.userName} users -"
        "z ${baseDir}/metadata 2770 ${config.host.userName} users -"
        "d ${baseDir}/cache 2770 ${config.host.userName} users -"
        "z ${baseDir}/cache 2770 ${config.host.userName} users -"
        "d ${baseDir}/blobs 2770 ${config.host.userName} users -"
        "z ${baseDir}/blobs 2770 ${config.host.userName} users -"
        "d ${baseDir}/generated 2770 ${config.host.userName} users -"
        "z ${baseDir}/generated 2770 ${config.host.userName} users -"
      ];

      virtualisation.oci-containers.containers."stash" = {
        volumes = [
          "${baseDir}/config:/root/.stash"
          "${baseDir}/data:/data"
          "${baseDir}/metadata:/metadata"
          "${baseDir}/cache:/cache"
          "${baseDir}/blobs:/blobs"
          "${baseDir}/generated:/generated"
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
