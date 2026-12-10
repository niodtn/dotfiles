{
  config,
  lib,
  ...
}: let
  cfg = config.nixos.docker.lanraragi;
in {
  options = {
    nixos.docker.lanraragi = lib.mkOption {
      type = lib.types.either lib.types.bool lib.types.port;
      default = false;
    };
  };

  config = lib.mkIf (cfg != false) {
    nixos.docker.enable = true;

    flake.aspects.nixos.nixos = lib.mkMerge [
      ({config, ...}: let
        port =
          if builtins.isInt cfg
          then cfg
          else 3000;
      in {
        virtualisation.oci-containers.containers.lanraragi = {
          image = "docker.io/difegue/lanraragi";
          ports = ["${toString port}:${toString port}"];
          autoStart = true;

          environment = let
            userName = config.host.userName;
            user = config.users.users.${userName};
          in {
            LRR_UID = toString user.uid;
            LRR_GID = toString config.users.groups.${user.group}.gid;
          };
        };
      })

      # Mount
      ({config, ...}: let
        baseDir = "/home/${config.host.userName}/lanraragi";
      in {
        virtualisation.oci-containers.containers.lanraragi.volumes = [
          "${baseDir}/content:/home/koyomi/lanraragi/content:z"
          "${baseDir}/database:/home/koyomi/lanraragi/database:z"
          "${baseDir}/thumb:/home/koyomi/lanraragi/thumb:z"
        ];

        systemd.tmpfiles.rules = [
          "d ${baseDir} 0755 ${config.host.userName} users -"
          "d ${baseDir}/content 0755 ${config.host.userName} users -"
          "d ${baseDir}/database 0755 ${config.host.userName} users -"
          "d ${baseDir}/thumb 0755 ${config.host.userName} users -"
        ];
      })
    ];
  };
}
