{ pkgs, config, lib, ... }:
let
  yaml = pkgs.formats.yaml { };

  configFile = yaml.generate "filebrowser-quantum.yaml" {
    server = {
      cacheDir = "/mnt/storage/filebrowser";
      database = {
        path = "/mnt/storage/filebrowser/filebrowser.sqlite";
      };
      sources = [
        {
          name = "files";
          path = "/mnt/storage/shared";
          config.defaultEnabled = true;
        }
      ];
    };
    http = {
      port = 8001;
    };
    auth = {
      adminUsername = "tysufa";
      adminPassword = "tempo";
      methods.password = {
        enabled = true;
      };
    };
  };
in
{
  users.users.filebrowser-quantum = {
    isSystemUser = true;
    group = "filebrowser-quantum";
  };
  users.groups.filebrowser-quantum = { };

  systemd.services.filebrowser-quantum = {
    description = "FileBrowser Quantum";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";
      User = "filebrowser-quantum";
      Group = "filebrowser-quantum";
      ExecStart = "${lib.getExe pkgs.filebrowser-quantum} -c ${configFile}";
      Restart = "on-failure";

      # Automatically manages /var/lib/filebrowser-quantum & /var/cache/filebrowser-quantum
      StateDirectory = "filebrowser-quantum";
      CacheDirectory = "filebrowser-quantum";

      # Hardening (grant write access only to your configured sources)
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      ReadWritePaths = [
        "/mnt/storage/shared"
        "/mnt/storage/filebrowser"
      ];
      NoNewPrivileges = true;

      Environment = [
        "FILEBROWSER_ADMIN_PASSWORD=tempo"
      ];
    };
  };
}
