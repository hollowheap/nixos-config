{ config, ... }:

{
  services = {
    resolved = {
      enable = true;
      settings = {
        Resolve = {
          DNS = [
            "1.1.1.2#security.cloudflare-dns.com"
            "1.0.0.2#security.cloudflare-dns.com"
            "2606:4700:4700::1112#security.cloudflare-dns.com"
            "2606:4700:4700::1002#security.cloudflare-dns.com"
          ];
          DNSOverTLS = "opportunistic";
          FallbackDNS = [ "9.9.9.9#dns.quad9.net" ];
        };
      };
    };

    tailscale = {
      enable = true;
      extraSetFlags = map (u: "--operator=${u}") config.users.adminUsers;
      useRoutingFeatures = "both";
    };
  };

  networking.modemmanager.enable = false;
  systemd.services.NetworkManager-wait-online.enable = false;
}
