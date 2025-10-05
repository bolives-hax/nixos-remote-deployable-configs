{
	oliveHardwareConfigs = {
		network.phoenixNap.bondInterfaces = [ "enp1s0f0" "enp1s0f1" ];
                storage =  {
                  systemRaidDisks = [
                    "/dev/disk/by-path/pci-0000:00:1f.2-ata-1"
                    "/dev/disk/by-path/pci-0000:00:1f.2-ata-2"
                  ];
                };
	};
	
}
