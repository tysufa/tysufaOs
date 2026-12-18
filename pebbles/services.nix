{ inputs, config, pkgs, ... }: {

  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  environment.etc."opencloud-admin-pass".text = ''
    IDM_ADMIN_PASSWORD=tempo
  '';

  services = {
      
    tailscale.enable = true;

    opencloud = {
      enable = true;
      package = pkgs.opencloud;
      url = "https://cloud.tysufa.com";
      address = "127.0.0.1";
      port = 9200;
      environment = {
        PROXY_TLS = "false"; # Désactive HTTPS en interne derrière le reverse proxy
      };
      environmentFile = "/etc/opencloud-admin-pass";
      stateDir = "/mnt/storage/opencloud";
    };

    webdav = {
      enable = true;

      user = "tysufa";
      group = "users";

      environmentFile = config.sops.templates."webdav-env".path;

      settings = {
        address = "0.0.0.0"; # Listen on all network interfaces
        port = 8083;

        permissions = "CRUD";

        cors = {
          enabled = true;
          credentials = true;
        };

        users = [
          {
            username = "{env}ZOTERO_WEBDAV_USER";
            password = "{env}ZOTERO_WEBDAV_PASSWD";
            directory = "/mnt/storage/zotero";
            permissions = "CRUD";
          }
          {
            username = "{env}OBSIDIAN_WEBDAV_USER";
            password = "{env}OBSIDIAN_WEBDAV_PASSWD";
            directory = "/mnt/storage/obsidian";
            permissions = "CRUD";
          }
        ];
      };
    };

    homepage-dashboard = {
      enable = true;
      listenPort = 8082;

      allowedHosts = "homepage.tysufa.com,192.168.1.238:8082";

      services = [
        {
          "Accès Public" = [
            { "Arcalis" = {
              icon = "lunalytics";
              href = "https://tysufa.com";
              description = "My website";
              siteMonitor = "https://tysufa.com";
            }; }
            {
              "Filebrowser-Quantum" = [
                { 
                  "Filebrowser-Quantum (public)" = {
                    icon = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/webp/filebrowser-quantum.webp";
                    href = "https://shared.tysufa.com";
                    siteMonitor = "https://shared.tysufa.com";
                  }; 
                }
                { 
                  "Filebrowser-Quantum (private)" = {
                    icon = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/webp/filebrowser-quantum.webp";
                    href = "http://100.79.190.77:8001/";
                    siteMonitor = "http://100.79.190.77:8001/";
                  }; 
                }

              ];
            }

          ];
        }
        {
          "Academic Services" = [
            {
              "Zotero Cloud Vault" = {
                icon = "zotero";
                href = "http://192.168.1.238:8083";
                description = "Native background cloud storage for your library files";
                siteMonitor = "http://192.168.1.238:8083";
              };
            }
          ];
        }

        {
          "Medias" = [
            {
              "Audiobookshelf" = {
                icon = "audiobookshelf";
                href = "https://audiobookshelf.tysufa.com";
                siteMonitor = "https://audiobookshelf.tysufa.com";
              };
            }
            {
              "Kavita" = {
                icon = "kavita";
                href = "https://kavita.tysufa.com";
                siteMonitor = "https://kavita.tysufa.com";
              };
            }
            {
              "Jellyfin" = {
                icon = "jellyfin";
                href = "http://192.168.1.238:8096";
                siteMonitor = "http://192.168.1.238:8096";
              };
            }
            {
              "CopyParty" = {
                icon = "copyparty";
                href = "https://copyparty.tysufa.com";
                siteMonitor = "https://copyparty.tysufa.com";
              };
            }
            {
              "Fireshare" = {
                icon = "fireshare";
                href = "https://fireshare.tysufa.com";
                siteMonitor = "https://fireshare.tysufa.com";
              };
            }
            {
              "Immich" = {
                icon = "https://cdn.jsdelivr.net/gh/selfhst/icons/webp/immich.webp";
                href = "https://immich.tysufa.com";
                siteMonitor = "https://immich.tysufa.com";
              };
            }
            {
              "Opencloud" = {
                icon = "https://cdn.jsdelivr.net/gh/selfhst/icons/webp/opencloud.webp";
                href = "https://cloud.tysufa.com";
                siteMonitor = "https://cloud.tysufa.com";
              };
            }
          ];
        }

        {
          "Monitor" = [
            {
            "Beszel" = {
              icon = "beszel";
              href = "http://100.79.190.77:8090";
              description = "Monitoring serveur";
              widget = {
                type = "beszel";
                url = "http://127.0.0.1:8090";
                username = "tysufa@protonmail.com";
                password = "paralyze-starlight-occultist-hydrant-figurine-storm";
                systemId = "pebbles"; # Matches the system name in Beszel
                version = 2; # Required for newer Beszel releases
              };
            };
            }
          ];
        }
      ];
    };
  
    audiobookshelf = {
      enable = true;
      port = 8084;
      host = "0.0.0.0";
      openFirewall = true;
    };

    immich = {
      enable = true;
      port = 2283;
      host = "0.0.0.0";
      openFirewall = true;
      mediaLocation = "/mnt/storage/immich";
    };

    jellyfin = {
      enable = false;
      openFirewall = true;
    };

    kavita = {
      enable = true;
      dataDir = "/mnt/storage/kavita";
      settings = {
        Port = 5000;
        TokenKey = "@token_key@";
      };
      credentials = {
        token_key = config.sops.secrets."kavita-token-key".path;
      };
    };

    beszel.hub = {
      enable = true;
      host = "0.0.0.0"; # Listen on all interfaces (or "127.0.0.1" if behind a reverse proxy)
      port = 8090;      # Default port
    };

    beszel.agent = {
      enable = true;
      environment = {
        HUB_URL = "http://127.0.0.1:8090";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICXXoazXPd/5TsM5GeNH+xX2mwHdg+E1a0Bw7wwysWEz"; # Paste your Hub's public key here
        TOKEN = "94ff-e9b5fe709-3b45-98b1ee38ba"; # Paste your system token here
        LISTEN = "45876";
      };
    };
  };

  fileSystems."/var/lib/audiobookshelf" = {
    device = "/mnt/storage/audiobookshelf";
    fsType = "none";
    options = [ "bind" ];
    depends = [ "/mnt/storage" ]; # Ensures the big drive mounts first
  };

  networking.firewall.allowedTCPPorts = [ 9090 8082 8083 8084 3923 3910 8001 8085 8090];

}
