{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixosModules.systemSecurity;
in
{
  options = {
    nixosModules.systemSecurity.enable = lib.mkEnableOption "Enable rigorous authentication";
  };

  config = lib.mkIf cfg.enable {

    services = {
      gnome.gnome-keyring.enable = true;
      passSecretService.enable = true;
      pcscd.enable = true; # Smartcard service
      udev.packages = [ pkgs.yubikey-personalization ];
    };

    programs = {
      gnupg.agent = {
        enable = true;
        enableSSHSupport = true;
      };
      yubikey-manager.enable = true;
    };

    security.pam = {
      services = {
        login = {
          u2fAuth = true;
          enableGnomeKeyring = true;
        };
        sudo = {
          u2fAuth = true;
          sshAgentAuth = true;
        };
      };

      u2f = {
        enable = true;
        settings = {
          interactive = false; # Tells user to insert their key
          cue = false; # Tells user that they have to press the button
          origin = "pam://yubi";
        };
      };
    };

    environment.systemPackages = with pkgs; [
      seahorse
      yubioath-flutter
    ];
  };
}
