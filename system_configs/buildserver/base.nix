let
  disklessDefaultConfig = [
    ./../../modules/users/flandre.nix
    ./../../modules/environment/packages.nix
    ./../../modules/remotebuilds/default.nix
    ./../../modules/services/ssh/default.nix
    { system.stateVersion = "25.05"; }

    ./../../modules/sops.nix

    # everything that is dependent on the hardware
    ./../../hardware_modules/drivers/all.nix
    ./../../hardware_modules/bootloader/hybrid_disko.nix
  ];
in
{
  defaultConfig = [
    ./../../hardware_modules/disko/setup_raid1_boot.nix
  ]
  ++ disklessDefaultConfig;

  defaultConfigSingleDisk = [
    ./../../hardware_modules/disko/setup_single_disk_hybrid.nix
  ]
  ++ disklessDefaultConfig;
}
