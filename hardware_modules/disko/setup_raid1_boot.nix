# don't forget to include setup_raid1_boot.nix
{config,lib,...}: {
	disko.devices.disk = lib.listToAttrs (lib.imap0 (diskno: diskPath: {
		name = "disk${toString diskno}";
		value = {
        		type = "disk";
        		device = diskPath;
        		content = {
        		  type = "gpt";
        		  partitions = {
        		    BOOT = {
        		      size = "1M";
        		      type = "EF02"; # for grub MBR
        		    };
        		    ESP = {
        		      size = "500M";
        		      type = "EF00";
        		      content = {
        		        type = "mdraid";
        		        name = "boot";
        		      };
        		    };
        		    mdadm = {
        		      size = "100%";
        		      content = {
        		        type = "mdraid";
        		        name = "raid0";
        		      };
        		    };
        		  };
        		};
		};
	}) config.oliveHardwareConfigs.storage.systemRaidDisks);

	disko.devices.mdadm = {
      		boot = {
      		  type = "mdadm";
      		  level = 1;
      		  metadata = "1.0";
      		  content = {
      		    type = "filesystem";
      		    format = "vfat";
      		    mountpoint = "/boot";
      		    mountOptions = [ "umask=0077" ];
      		  };
      		};
      		raid0 = {
      		  type = "mdadm";
      		  level = 0;
      		  content = {
      		    type = "gpt";
      		    partitions = {
      		      primary = {
      		        size = "100%";
      		        content = {
      		          type = "filesystem";
      		          format = "ext4";
      		          mountpoint = "/";
      		        };
      		      };
      		    };
      		  };
      		};
    	};
}
