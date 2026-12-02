{
  services.technitium-dns-server = {
    enable = true;
    openFirewall = true;
    firewallTCPPorts = [
      53
      5380
    ];
    firewallUDPPorts = [
      53
    ];
  };
}
