{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  inputs.disko.url = "github:nix-community/disko";
  inputs.sops.url = "github:Mic92/sops-nix";
  inputs.nixosImages = {
    url = "path:/home/flandre/nixos-images";
  };
  inputs.nixosRaspberryPi = {
    url = "github:nvmd/nixos-raspberrypi/main";
    # above is master
    #url = "github:nvmd/nixos-raspberrypi/develop";
  };
  # TODO make this share nixpkgs with raspi one or main one depending on
  # which one we use (raspi overlay doesn't work against the newest unstable)
  inputs.orgmodeNvimDaemon = {
    #url = "path:/home/flandre/orgmode-tests-impure";
    url = "github:bolives-hax/nix-nvim-orgmode-daemon/crude-experiments";
    
    #inputs.nixpkgs.follows = "raspberryPi.inputs.nixpkgs;
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      sops,
      nixosImages,
      nixosRaspberryPi,
      orgmodeNvimDaemon,
    }@inputAttrs:
    {
      nixosConfigurations = let
	phoenix = (import ./host_configs/phoenix_nap/default.nix inputAttrs);
        raspberry_pi = (import ./host_configs/raspberry_pi/default.nix inputAttrs);
      in {
      	buildserver0 = phoenix.buildserver0;
        buildserver1 = phoenix.buildserver1;

        # for raspi unless you have an arm buildhost (TODO ampere configs) first build an
        # installer image <TODO link> then flash and boot it and then uses
        # nix run github:nix-community/nixos-anywhere -- --flake .#raspi4_home  --extra-files /tmp/tmp.Rr6fYmcBX3 --target-host root@nixos-installer --disk-encryption-keys /tmp/secret.key  /tmp/tmp.UF9dzgDv2f
        # TODO the script exposed by my module is broken (due to cross compilation) so you will have to manually conduct it ... 
        #
        # TODO write into the readme how --disk-encryption-keys works along with disko but in essence 

        #    settings = {
        #      # I prefer it interactive
        #      allowDiscards = true;
        #      keyFile = "/tmp/secret.key";  <------------- holds the secret
        #    };
        # TODO include into guide  that "echo -n <pw> | pass -insert -m <pw_slot_name>" is needed so we don't have a \n
        #
        #  nix run github:nix-community/nixos-anywhere -- --flake .#raspi4_home --extra-files /tmp/tmp.Rr6fYmcBX3 --disk-encryption-keys /tmp/secret.key <(pass show raspi4_home_luks_passphrase) --phases disko,install,reboot --target-host root@nixos-installer

        # TODO include in guide how from then on 
        #   nixos-rebuild switch --fast  --flake .#raspi4_home --target-host root@raspi4_nixos --build-host root@raspi4_nixos
        # can be used , and the importance of the --fast flag as otherwise we gonna get issues
        raspi4_home = raspberry_pi.raspi4_home;
      };
    };
}
