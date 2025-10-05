{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  inputs.disko.url = "github:nix-community/disko";
  inputs.sops.url = "github:Mic92/sops-nix";
  inputs.nixosImages = {
    url = "path:/home/flandre/nixos-images";
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      sops,
      nixosImages,
    }@inputAttrs:
    {
      nixosConfigurations = let
	phoenix = (import ./host_configs/phoenix_nap/default.nix inputAttrs);
      in {
      	buildserver0 = phoenix.buildserver0;
        buildserver1 = phoenix.buildserver1;
      };
    };
}
