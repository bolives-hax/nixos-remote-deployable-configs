{config,lib,...}: 
  with config.oliveHardwareConfigs.network;
  with raspberryPi4Lan;
{
    boot.kernelParams = let
    ip = (builtins.elemAt lanV4Addresses 0).address;
  
    # could also do ${toString defaultGatewayAddress} but i like
    # the verbosity this adds
    gw = lib.optionalString (defaultGatewayAddress != null)
      defaultGatewayAddress;
      # TODO write a function to convert prefix length to netmask
    mask = "255.255.255.0";
    hostname = config.networking.hostName;
    dev = builtinEthernetInterface;
    # if we use dhcp it won't use our static ip
  in [ "ip=${ip}::${gw}:${mask}:${hostname}:${dev}:off" ];
  #in [ "ip=${ip}::${gw}:${mask}:${hostname}:${dev}:dhcp" ];

  boot.initrd = {
    # not actually 1000% sure if these are needed but first 2 are highly likely
    # thus i included them for good measure
    availableKernelModules = [  "usb-storage" "usbhid" "uas" ];
    network = {
      enable = true;
      ssh = {
        enable = true;
        port = 2222;
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDO9RO+bfBH9R6s7/127fmSqressxsGC6Y52fmKskLM7 flandre@nixos"
        ];
        # don't actually do this (and especially don't upload it to git like me) ... TODO find a proper
        # way to do this using the raspi bootloader  (passing a quoted string won't work here yet)
        hostKeys = [ ./../../host_keys_insecure/raspi4_home ];
        #shell = "/bin/cryptsetup-askpass"; < could be used if you don't want to expose a shell ig
        shell = "/bin/sh"; # leave shell for debug purposes 
      };
    };
  };
}
