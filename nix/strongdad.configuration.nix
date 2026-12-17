{ config, lib, pkgs, primaryUser, ... }: {
  imports = [
    ./hardware/strongdad.nix
    ./disks/strongdad.nix
    ./profiles/base.nix
  ];

  networking.hostName = "strongdad";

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
