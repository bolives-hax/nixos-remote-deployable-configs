{
  oliveHardwareConfigs = {
    network.phoenixNap.bondInterfaces = [
      "enp1s0f0"
      "enp1s0f1"
    ];
    storage.systemSingleDisk = "/dev/disk/by-path/pci-0000:00:1f.2-ata-1";
  };
  networking.interfaces.bond0.macAddress = "0c:c4:7a:20:19:ae";

}
