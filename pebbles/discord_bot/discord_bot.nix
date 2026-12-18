{ config, pkgs, ... }:

let
  pythonEnv = pkgs.python3.withPackages (ps: [
    ps.discordpy
  ]);
in
{
  # Stays owned by root (0400); systemd LoadCredential exposes it safely to the service
  sops.secrets."discord_bot_token" = {
    restartUnits = [ "super-bot.service" ];
  };

  systemd.services.super-bot = {
    description = "Super Discord Bot";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      PYTHONUNBUFFERED = "1"; # Makes print() show up immediately in journalctl
    };

    serviceConfig = {
      ExecStart = "${pythonEnv}/bin/python ${./discord_bot.py}";
      DynamicUser = true;
      LoadCredential = [
        "discord-token:${config.sops.secrets."discord_bot_token".path}"
      ];
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}
