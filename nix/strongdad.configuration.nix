{ config, lib, pkgs, primaryUser, ... }: {
  imports = [
    ./hardware/strongdad.nix
    ./disks/strongdad.nix
    ./profiles/base.nix
  ];

  networking.hostName = "strongdad";

  # Server box: static LAN address instead of the repo's NetworkManager default.
  # (The pfSense DHCP static map for this MAC hands out 10.0.0.125; keep the
  # host on its long-standing 10.0.0.13 instead.)
  networking.networkmanager.enable = lib.mkForce false;
  networking.useDHCP = false;
  networking.interfaces.eno1.ipv4.addresses = [
    { address = "10.0.0.13"; prefixLength = 24; }
  ];
  networking.defaultGateway = "10.0.0.1";
  networking.nameservers = [ "10.0.0.1" ];

  # Incus — the VM/system-container manager this box is here to try.
  # nftables backend is required alongside Incus; the repo's common network
  # module leaves the firewall disabled, so incusbr0 needs no extra ports.
  # nixpkgs 25.11's default incus-lts (6.0.6) is marked insecure; use the
  # in-tree incus (7.0.0) instead.
  virtualisation.incus.enable = true;
  virtualisation.incus.package = pkgs.incus;
  networking.nftables.enable = true;
  users.users.${primaryUser}.extraGroups = [ "incus-admin" ];

  system.stateVersion = "25.11";
}
