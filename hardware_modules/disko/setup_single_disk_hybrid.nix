{ config, lib, ... }:
{
  disko.devices.disk.disk0 = {
    type = "disk";
    device = config.oliveHardwareConfigs.storage.systemSingleDisk;
    content = {
      type = "gpt";
      partitions = {
        BOOT = {
          size = "1M";
          type = "EF02"; # for grub MBR
        };
        ESP = {
          size = "500M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        mdadm = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
