# Disko disk layout for strongdad: GPT with BIOS-boot + ESP, btrfs root on the
# 512 GB Samsung NVMe. Addressed by /dev/disk/by-id so the two USB sticks that
# may still be plugged in (sda/sdb) can never be selected as the target.
{ lib, ... }:
{
  disko.devices = {
    disk.main = {
      device = lib.mkDefault "/dev/disk/by-id/nvme-SAMSUNG_MZVLB512HBJQ-000H1_S4GLNX0RC22814";
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            name = "boot";
            size = "1M";
            type = "EF02";
          };
          esp = {
            name = "ESP";
            size = "500M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
            };
          };
          root = {
            name = "root";
            size = "100%";
            content = {
              type = "filesystem";
              format = "btrfs";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
