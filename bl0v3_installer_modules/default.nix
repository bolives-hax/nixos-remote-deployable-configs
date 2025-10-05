{ options, lib, ... }:
{
  options = with lib; {

    #
    # TODO actualy import the disko setup based on
    # which of these are set since we now have the
    # logic for this theoretically
    #
    oliveHardwareConfigs.storage = mkOption {
      type = lib.types.attrTag {
        #phoenixNap.systemRaidDisks = mkOption {
        systemSingleDisk = mkOption {
          type = types.string;
          # TODO V find out how to expose then force
          #type = ((options.disko.devices.type.getSubOptions {})
          #	.disk.type.getSubOptions {}).device
          # to remain compatible with disko
        };
        #phoenixNap.systemRaidDisks = mkOption {
        systemRaidDisks = mkOption {
          type = types.listOf types.string;
          # TODO V find out how to expose then force
          #type = ((options.disko.devices.type.getSubOptions {})
          #	.disk.type.getSubOptions {}).device
          # to remain compatible with disko
        };
      };
    };

    oliveHardwareConfigs.network = mkOption {
      type = types.attrTag {
         phoenixNap = {
            wanV4Addresses = lib.mkOption {
              type =
                lib.types.nonEmptyListOf
                  (options.networking.interfaces.type.getSubOptions { }).ipv4.addresses.type.nestedTypes.elemType;
            };
            defaultGatewayAddress = (options.networking.defaultGateway.type.getSubOptions { }).address;
            bondInterfaces = mkOption {
              type = types.listOf types.string;
            };
         };
         raspberryPi4Lan = {
            lanV4Addresses = lib.mkOption {
              type =
                lib.types.nonEmptyListOf
                  (options.networking.interfaces.type.getSubOptions { }).ipv4.addresses.type.nestedTypes.elemType;
            };
            # TODO V make this optional
           # defaultGatewayAddress = mkOption {
           #   type = (options.networking.defaultGateway.type.getSubOptions { }).address.type;
           # };
         };#
      };
    };

    system.build.oliveInstallerScript = lib.mkOption {
      type = lib.types.package;
    };
    # V todo
    oliveInstaller = {
      targetHostUsername = lib.mkOption {
        type = (options.users.users.type.getSubOptions { }).name.type;
        default = "root";
      };
      targetHostAddress = lib.mkOption {
        # TODO take v4 and v6 OR even a hostname
        type =
          ((options.networking.interfaces.type.getSubOptions { }).ipv4.addresses.type.getSubOptions { })
          .address.type;
        # TODO maybe it would be a good idea to check some locations for default
        # values
      };
    };

  };

}
