{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixosModules.networkingTools;
in
{
  options = {
    nixosModules.networkingTools.enable = lib.mkEnableOption "Enables networking tools";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      nmap
      proton-vpn
      proton-vpn-cli
      qbittorrent
      tor
      traceroute
      wireshark
    ];
  };
}
