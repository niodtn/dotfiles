{lib, ...}: {
  config = {
    nixos.docker.enable = true;

    flake.aspects.nixos.nixos = lib.mkMerge [
      # Hydrus Network
      ({...}: let
        port = 5800;
        baseDir = "/var/lib/hydrus";
      in {
        virtualisation.oci-containers = {
          containers.hydrus = {
            image = "ghcr.io/hydrusnetwork/hydrus:latest";
            ports = [
              "${toString port}:${toString port}"
              "45869:45869"
            ];
            autoStart = true;
            environment = {TZ = "Asia/Seoul";};
            volumes = ["${baseDir}/db:/opt/hydrus/db"];
          };
        };

        systemd.tmpfiles.rules = [
          "d ${baseDir} 0755 1000 1000 -"
          "d ${baseDir}/db 0755 1000 1000 -"
          "z ${baseDir} 0755 1000 1000 -"
          "z ${baseDir}/db 0755 1000 1000 -"
        ];
      })

      # hyAway
      ({...}: let
        port = 5801;
      in {
        virtualisation.oci-containers = {
          containers.hyaway = {
            image = "ghcr.io/hyaway/hyaway:latest";
            ports = ["${toString port}:80"];
            autoStart = true;

            extraOptions = [
              "--read-only"
              "--tmpfs=/var/cache/nginx:rw,noexec,nosuid,size=64m"
              "--tmpfs=/var/run:rw,noexec,nosuid,size=16m"
              "--cap-drop=ALL"
              "--cap-add=NET_BIND_SERVICE"
              "--cap-add=CHOWN"
              "--cap-add=SETGID"
              "--cap-add=SETUID"
              "--memory=128m"
              "--cpus=0.5"
            ];
          };
        };
      })

      # Hydrui
      ({...}: let
        port = 5802;
      in {
        virtualisation.oci-containers = {
          containers.hydrui = {
            image = "ghcr.io/hydrui/hydrui:edge";
            ports = ["${toString port}:8080"];
            autoStart = true;
          };
        };
      })

      # Backup
      ({pkgs, ...}: {
        services.restic.backups.hydrus = {
          initialize = true;
          paths = ["/var/lib/containers/hydrus"];
          repository = "/var/backups/restic-hydrus";
          passwordFile = "${pkgs.writeText "restic-hydrus-password" "restic-hydrus-password"}";
          backupPrepareCommand = "${pkgs.systemd}/bin/systemctl stop podman-hydrus.service";
          backupCleanupCommand = "${pkgs.systemd}/bin/systemctl start podman-hydrus.service";
          pruneOpts = ["--keep-daily 3"];
          timerConfig = {
            OnCalendar = "06:00";
            Persistent = true;
          };
        };
      })
    ];
  };
}
