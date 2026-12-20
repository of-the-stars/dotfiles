{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
# let
#   pkgsUnstable = import inputs.nixpkgs-unstable {
#     inherit (pkgs.stdenv.hostPlatform) system;
#     inherit (config.nixpkgs) config;
#   };
# in
{
  options = {
    modules.kde-config.enable = lib.mkEnableOption "Enable KDE Plasma";
  };

  config = lib.mkIf config.modules.kde-config.enable {
    # Enable Plasma
    services = {
      desktopManager.plasma6.enable = true;

      # Default display manager for Plasma
      displayManager.plasma-login-manager.enable = true;
    };

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      plasma-browser-integration
      konsole
      elisa
    ];

    programs = {
      kde-pim.enable = false; # don't also install Akonadi and its dependants
    };
  };
}
