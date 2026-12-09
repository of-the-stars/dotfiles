{
  config,
  pkgs,
  lib,
  ...
}:
{
  options = {
    modules.networking-tools.enable = lib.mkEnableOption "Enables networking tools";
  };

  config = lib.mkIf config.modules.networking-tools.enable {
    environment.systemPackages = with pkgs; [
      nmap
      proton-vpn
      proton-vpn-cli
      qbittorrent
      traceroute
      wireshark
    ];
  };
}
