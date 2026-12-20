{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [
    ./terminal.nix
    ./media-tools.nix
    ./networking-tools.nix
    ./virtual-machines.nix
    ./system-security.nix
  ]
  # Desktop configs
  ++ [
    ./kde-config.nix
    ./niri-config.nix
  ];

  config = {
    nixosModules.terminal.enable = lib.mkDefault false;
    nixosModules.terminal.extra.enable = lib.mkDefault false;

    nixosModules.mediaTools.enable = lib.mkDefault false;
    nixosModules.mediaTools.extra.enable = lib.mkDefault false;

    nixosModules.networkingTools.enable = lib.mkDefault false;
    nixosModules.systemSecurity.enable = lib.mkDefault false;
    nixosModules.virtualMachines.enable = lib.mkDefault false;

    # Makes each host choose their desktop setup
    nixosModules.kdeConfig.enable = lib.mkDefault false;
    nixosModules.niriConfig.enable = lib.mkDefault false;
  };
}
