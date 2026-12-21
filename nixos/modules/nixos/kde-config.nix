{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  cfg = config.nixosModules.kdeConfig;
in
{
  options = {
    nixosModules.kdeConfig.enable = lib.mkEnableOption "Enable KDE Plasma";
  };

  config = lib.mkIf cfg.enable {
    services = {
      desktopManager.plasma6.enable = true;

      displayManager = {
        plasma-login-manager.enable = true;
        sddm.enable = true;
      };
    };

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa
      gwenview
      kate
      konsole
      okular
      plasma-browser-integration
      qrca
      spectacle
    ];

    programs = {
      kde-pim.enable = false; # don't also install Akonadi and its dependants
    };
  };
}
