
{
  nixpkgs,
  disko,
  sops,
  nixosRaspberryPi,
  orgmodeNvimDaemon,
  ...
}:
let
  raspberry_pi_aarch64 =
    _installerModules: extraModules: name: passHostKeyIden:
    nixosRaspberryPi.lib.nixosSystem {
      system = "aarch64-linux";
      # V use the nixpkgs provided by us not the default from
      # nixosRaspberryPi project
      #inherit nixpkgs; # TODO this is broken until
      # TODO https://github.com/nvmd/nixos-raspberrypi/issues/90 status / progress is checked
      specialArgs = {
        inherit nixpkgs ;
        nixos-raspberrypi = nixosRaspberryPi;
      };

      modules =
        let
          installerModules = _installerModules ++ [
            #./../../hardware_modules/phoenix_nap/2x_eth_bond.nix
            ./../../bl0v3_installer_modules/default.nix
          ];
        in
        [
          ({lib,...}: {
            # using _'s leads to unexpected problems
          networking.hostName = lib.replaceStrings ["_"] ["-"]
              name;
          })
          nixosRaspberryPi.nixosModules.raspberry-pi-4.base
          disko.nixosModules.disko
          sops.nixosModules.sops

          # TODO rename
          (import ./../../bl0v3_installer_modules/setup.sh.nix {
            inherit name installerModules passHostKeyIden;
            # V aarch64 has no kexec yet
            hasKexec = false;
          })

        ]
        ++ installerModules
        ++ extraModules;
    };

  #  phoenix_buildserver {addr = "..."; gw = "...";} name:
  raspi4_home =
    { address, gw }:
    raspberry_pi_aarch64 [
      {
        # TODO actually do something with this information also
        oliveHardwareConfigs.network.raspberryPi4Lan = {
          defaultGatewayAddress = gw;
          lanV4Addresses = [
            {
              inherit address;
              prefixLength = 24;
            }
          ];
        };
      }
      {
        oliveInstaller = {
          targetHostAddress = address;
        };
      }
      ./raspi4_home.nix

      # TODO remove this
      { users.users.root.password = "root"; }
      { users.users.flandre.password = "root"; }


      # TODO V outsource these things 
      orgmodeNvimDaemon.nixosModules.default

      # TODO V find out to which capacity we actually need
      #       overrides
      {
        nixpkgs.overlays = [
      (super: self: {
        piper-tts = self.piper-tts.override {
          withTrain = false;
          withHTTP = true;
        };
      })
        ];
      }

    ] (import ./../../system_configs/raspi_home/base.nix).raspi4DefaultConfig;


in
{

  raspi4_home = raspi4_home {
    address = "192.168.2.144";
    gw = "192.168.2.1";
  } "raspi4_home" "raspi4_home_ed25519_hostkey";

}
