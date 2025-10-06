({config,lib,...}: 
with config.oliveHardwareConfigs.network.raspberryPi4Lan;
{
  # so mdns works TODO maybe put in own modules/services dir
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    allowInterfaces = [
      builtinEthernetInterface
    ];
  };
  networking.interfaces.${builtinEthernetInterface}.ipv4.addresses = lanV4Addresses;
  networking.defaultGateway = lib.optionalAttrs (defaultGatewayAddress != null) {
    address = defaultGatewayAddress;
  };
  networking.nameservers = lib.optional (defaultGatewayAddress != null)
    defaultGatewayAddress;
})
