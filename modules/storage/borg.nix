{
  lib,
  config,
  ...
}:
{
  flake.modules.nixos.agenix =
    nixosArgs@{ pkgs, ... }:
    let
      inherit (lib)
        mkMerge
        mapAttrs'
        nameValuePair
        flip
        mkIf
        ;

      persist = nixosArgs.config.environment.persistence."/persistent" or { };
      userName = config.flake.meta.owner.username;
      userPersist = (
        persist.users.${userName} or {
          directories = [ ];
          files = [ ];
        }
      );
      userDirsRaw = userPersist.directories;
      userFilesRaw = userPersist.files;

      normDir =
        v:
        if builtins.isString v then v else (v.directory or (throw "impermanence: directory attr missing"));
      userDirs = map normDir userDirsRaw;
      userFiles = map (
        v:
        if builtins.isString v then v else (v.path or v.file or (throw "impermanence: file path missing"))
      ) userFilesRaw;

      toHome = p: "/home/${userName}/${p}";
      pathsCommon = [
        "/etc/nixos"
        "/var/lib"
      ]
      ++ (map toHome userDirs)
      ++ (map toHome userFiles);

      excludesCommon = [
        "**/.cache"
        "/nix"
        "/var/lib/docker"
        "/var/lib/systemd"
        "/var/lib/libvirt"
        "**/target"
        "/home/*/go/bin"
        "/home/*/go/pkg"
        "*/Cache"
        ".config/Slack/logs"
        ".config/Code/CachedData"
        ".container-diff"
        ".npm/_cacache"
        "*/node_modules"
        "*/bower_components"
        "*/_build"
        "*/.tox"
        "*/venv"
        "*/.venv"
        "**/1Password"
      ];

      pruneKeep = {
        within = "7d";
        daily = 14;
        weekly = 8;
        monthly = 12;
      };

      mkBackupJob = name: extra: {
        services.borgbackup.jobs.${name} = {
          paths = pathsCommon;
          exclude = excludesCommon;
          compression = extra.compression or "auto,zstd";
          prune.keep = pruneKeep;
          startAt = extra.startAt or "daily";
          extraCreateArgs = [ "--stats" ] ++ (extra.extraCreateArgs or [ ]);
          # Per-job fields:
          repo = extra.repo;
          encryption = extra.encryption;
          environment = extra.environment or { };
          # Both repositories already exist. Never initialize one after an access failure.
          doInit = false;
          failOnWarnings = false;
          persistentTimer = true;
          user = extra.user or "root";
        };
      };

    in
    mkMerge [
      {
        programs.ssh.knownHosts."c68ll699.repo.borgbase.com" = {
          hostNames = [ "c68ll699.repo.borgbase.com" ];
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMS3185JdDy7ffnr0nLWqVy8FaAQeVh1QYUSiNpW5ESq";
        };
        systemd.tmpfiles.rules = [
          "d /backups/borg 0750 root root -"
        ];
        age.secrets.borgPassphrase = {
          generator.script = "passphrase";
          rekeyFile = ./borgPassphrase.age;
        };
        age.secrets.darkestForestSshKey.rekeyFile = ./darkestForestSshKey.age;
      }

      # Local job (waits for /backups to be mounted)
      (mkBackupJob "local" {
        repo = "/backups/borg";
        startAt = "Sun 14:00";
        encryption = {
          mode = "repokey-blake2";
          passCommand = "cat ${nixosArgs.config.age.secrets.borgPassphrase.path}";
        };
        compression = "auto,zstd";
      })

      {
        # Keep stale-lock detection independent of whichever network interface is up.
        services.borgbackup.jobs.local = {
          environment.BORG_HOST_ID = "${nixosArgs.config.networking.hostName}@${nixosArgs.config.networking.hostId}";
          extraArgs = [ "--lock-wait=60" ];
        };
        systemd.services."borgbackup-job-local".after = [ "backups.mount" ];
        systemd.services."borgbackup-job-local".requires = [ "backups.mount" ];
      }

      (mkBackupJob "borgbase" {
        repo = "c68ll699@c68ll699.repo.borgbase.com:repo";
        startAt = "14:00";
        encryption = {
          mode = "repokey-blake2";
          passCommand = "cat ${nixosArgs.config.age.secrets.borgPassphrase.path}";
        };
        environment = {
          BORG_RSH = "ssh -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=20 -o ConnectionAttempts=3 -o ServerAliveInterval=10 -o ServerAliveCountMax=30 -i ${nixosArgs.config.age.secrets.darkestForestSshKey.path}";
        };
        compression = "auto,lz4";
      })

      {
        systemd.services = {
          "notify-problems@" = {
            enable = true;
            serviceConfig = {
              Type = "simple";
              User = userName;
              Environment = [
                "XDG_RUNTIME_DIR=/run/user/1000"
                "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus"
              ];
            };
            environment.SERVICE = "%i";
            script = ''
              ${pkgs.libnotify}/bin/notify-send -t 5000 -u critical "$SERVICE FAILED!" \
                "Run: journalctl -u $SERVICE"
            '';
          };
        }
        // flip mapAttrs' nixosArgs.config.services.borgbackup.jobs (
          name: value:
          nameValuePair "borgbackup-job-${name}" {
            unitConfig.OnFailure = "notify-problems@%i.service";

            wants = mkIf (name == "borgbase") [ "network-online.target" ];
            after = mkIf (name == "borgbase") [ "network-online.target" ];
          }
        );

      }
    ];
}
