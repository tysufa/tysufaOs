{pkgs, lib, config, ...}:

{

specialisation.focus.configuration = {
    system.nixos.tags = [ "focus" ];

    # Override the module option
    programs.steam.enable = lib.mkForce false;

    # Filter out base packages
    environment.systemPackages = lib.mkForce (
      lib.filter (pkg: pkg != pkgs.zen-sine) config.environment.systemPackages
    );
  };

}
