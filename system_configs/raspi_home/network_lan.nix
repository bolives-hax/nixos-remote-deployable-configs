({config,...}: with config.oliveHardwareConfigs.network.raspberryPi4Lan; {
  # ip<client-IP-number>:[<server-id>]:<gateway-IP-number>:<netmask>:<client-hostname>:<interface>:{dhcp|dhcp6|auto6|on|any|none|off}
  #boot.kernelParams = [ "ip=192.168.2.144::192.168.2.1:255.255.255.0:rpi-initrd:eth0:off" ];
  boot.kernelParams = [ "ip=dhcp" ];
  # TODO use module config
  networking.interfaces.end0 = {
    ipv4.addresses = [
      {
        address = "192.168.2.144";
        prefixLength = 24;
      }
    ];
    #lanV4Addresses;
  };
})
