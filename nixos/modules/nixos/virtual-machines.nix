{
  config,
  pkgs,
  lib,
  stellae,
  ...
}:
let
  cfg = config.nixosModules.virtualMachines;
in
{
  options = {
    nixosModules.virtualMachines.enable = lib.mkEnableOption "Enable virtual machine tools";
  };

  config = lib.mkIf cfg.enable {
    virtualisation = {
      virtualbox.host.enable = true;
      libvirtd.enable = true;
      spiceUSBRedirection.enable = true;
    };

    programs.virt-manager.enable = true;

    users = {
      groups.libvirtd.members = [ "${stellae.username}" ];
      extraGroups.vboxusers.members = [ "${stellae.username}" ];
    };
  };
}
