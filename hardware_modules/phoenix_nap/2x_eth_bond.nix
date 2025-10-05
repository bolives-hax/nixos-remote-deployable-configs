{config, lib, options, ...}: {
  config = {
  	networking.defaultGateway = {
  	  address = config.oliveHardwareConfigs.network.phoenixNap.defaultGatewayAddress;
  	  interface = "bond0.3";
  	};
  	networking.useDHCP = false;
  	networking.bonds.bond0 = {
  	  interfaces = config.oliveHardwareConfigs.network.phoenixNap.bondInterfaces;
  	  driverOptions = {
  	    miimon = "100";
  	    #mode = "active-backup";
  	    #mode = "802.3ad";
  	    #  TODO is there a better way?
  	    mode = "802.3ad";
            xmit_hash_policy = "layer3+4";
            lacp_rate = "fast";
  	  };
  	};
  	networking.vlans = {
  	  "bond0.3" = {
  	    id = 3;
  	    interface = "bond0";
  	  };
  	};
  	networking.interfaces."bond0.3".ipv4.addresses = 
	    config.oliveHardwareConfigs.network.phoenixNap.wanV4Addresses;

	# TODO 
  	users.users.root.openssh.authorizedKeys.keys = [
  	  "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDO9RO+bfBH9R6s7/127fmSqressxsGC6Y52fmKskLM7 flandre@nixos"
  	  "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPSFcl87fTpg5Kd5YyxFXbkF8L10nGYMk+6fCynFRIsN flandre@nixos"
  	];
	# TODO 
  	networking.nameservers = [
  	  "9.9.9.9"
  	  "9.9.8.8"
  	];
  };
}
