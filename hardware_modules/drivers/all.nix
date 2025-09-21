{ modulesPath, ... }: {
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
  # TODO with not-detected.nix the below shouldn't be needed right?
  boot.kernelModules = [
    "xhci_pci"
    "nvme"
    "usbhid"
    "bonding"
  ];
}
