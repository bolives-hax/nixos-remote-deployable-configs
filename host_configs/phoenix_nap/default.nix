{
  nixpkgs,
  nixosImages,
  disko,
  sops,
  ...
}:
let
  phoenix_x86_multidisk =
    _installerModules: extraModules: name: passHostKeyIden:
    nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit nixpkgs nixosImages;
        stypes = ../../special_types.nix;
      };

      modules =
        let
          installerModules = _installerModules ++ [
            ./../../hardware_modules/phoenix_nap/2x_eth_bond.nix
            ./../../bl0v3_installer_modules/default.nix
          ];
        in
        [
          disko.nixosModules.disko
          sops.nixosModules.sops

          # TODO rename
          (import ./../../bl0v3_installer_modules/setup.sh.nix {
            inherit name installerModules passHostKeyIden;
          })

        ]
        ++ installerModules
        ++ extraModules;
    };

  #  phoenix_buildserver {addr = "..."; gw = "...";} name:
  phoenix_buildserver_s0-d1-small-ash =
    { address, gw }:
    phoenix_x86_multidisk [
      {
        oliveHardwareConfigs.network.phoenixNap = {
          defaultGatewayAddress = gw;
          wanV4Addresses = [
            {
              inherit address;
              prefixLength = 31;
            }
          ];
        };
      }
      {
        oliveInstaller = {
          targetHostAddress = address;
        };
      }
      ./s0-d1-small-ash.nix
    ] (import ./../../system_configs/buildserver/base.nix).defaultConfig;

  phoenix_buildserver_s0-d1-medium-sea =
    { address, gw }:
    phoenix_x86_multidisk [
      {
        oliveHardwareConfigs.network.phoenixNap = {
          defaultGatewayAddress = gw;
          wanV4Addresses = [
            {
              inherit address;
              prefixLength = 31;
            }
          ];
        };
      }
      {
        oliveInstaller = {
          targetHostAddress = address;
        };
      }
      ./s0-d1-medium-sea.nix
    ] (import ./../../system_configs/buildserver/base.nix).defaultConfigSingleDisk;

in
{
  buildserver0 = phoenix_buildserver_s0-d1-small-ash {
    address = "131.153.238.209";
    gw = "131.153.238.208";
  } "buildserver0" "buildserver0_ed25519_hostkey";

  buildserver1 = phoenix_buildserver_s0-d1-medium-sea {
    address = "131.153.165.125";
    gw = "131.153.165.126";
  } "buildserver1" "buildserver1_ed25519_hostkey";

}
