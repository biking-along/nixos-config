{
  services.technitium-dns-server = {
    enable = true;
    openFirewall = true;
    firewallTCPPorts = [
      53
    ];
    firewallUDPPorts = [
      53
    ];
  };
}
