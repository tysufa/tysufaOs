{pkgs, config, lib, ...}:
let
  yaml = pkgs.format.yaml {};

  configFile = yaml.generate "filebrowser-quantum.yaml" {

    server = {
      port = 8001;
      listen = "127.0.0.1";
      baseUrl = "/";
      dataBase = "/mnt/storage/filebrowser/filebrowser.db"
      cacheDir = "/mnt/storage/filebrowser";
      sources = [
        {
          name = "files";
          path = "/mnt/storage/shared";
          config.defaultEnabled = true;
        }
      ];
    }
    auth = {
      adminUsername = "admin";
      methods.password.enabled = true;
    };
  }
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
      ProtectHome = true;
      ReadWritePaths = [ "/mnt/storage/shared" ];
      NoNewPrivileges = true;
    };
  };
}
