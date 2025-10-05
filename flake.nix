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

  outputs =
    {
      self,
      nixpkgs,
      disko,
      sops,
      nixosImages,
      nixosRaspberryPi,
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
        # nix run github:nix-community/nixos-anywhere -- --flake .#raspi4_home   --target-host root@192.168.2.185
        # TODO the script exposed by my module is broken (due to cross compilation) so you will have to manually conduct it ... 
        raspi4_home = raspberry_pi.raspi4_home;
      };
    };
}
