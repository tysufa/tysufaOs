{pkgs, lib, config, ...}:

{

specialisation.focus.configuration = {
    system.nixos.tags = [ "focus" ];

    # Override the module option
    programs.steam.enable = lib.mkForce false;
  programs.steam.gamescopeSession.enable = false;

    # Filter out base packages
    environment.systemPackages = lib.mkForce (
      lib.filter (pkg: lib.getName pkg != "zen-browser-autoconfig") config.environment.systemPackages
    );
};

}
