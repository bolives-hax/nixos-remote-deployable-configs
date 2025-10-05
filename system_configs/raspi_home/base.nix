


{


  raspi4DefaultConfig = [
    ./../../hardware_modules/disko/setup_raspi_encrypted_usb.nix
    ./../../modules/users/flandre.nix
    ./../../modules/environment/packages.nix
    ./../../modules/services/ssh/default.nix
    #{ system.stateVersion = "25.05"; }
  ];
}
