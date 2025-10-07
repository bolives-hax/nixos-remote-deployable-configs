
let
  genericRaspiHomeConfig =[
    ./network_lan.nix
  ];

in {


  raspi4DefaultConfig = [
    ./../../hardware_modules/disko/setup_raspi_encrypted_btrfs_usb.nix 
    ./../../modules/boot/raspi4_remote_unlock_debug.nix
    ./../../modules/sops/raspi4_home.nix
    ./../../modules/users/flandre.nix
    ./../../modules/environment/packages.nix
    ./../../modules/services/ssh/default.nix

    ./../../modules/services/asterisk/orgmode_nvim_speedport.nix
    #{ system.stateVersion = "25.05"; }
  ] ++ genericRaspiHomeConfig;
}
