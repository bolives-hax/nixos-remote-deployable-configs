{config,...}: {

  users.users.remotebuild = {
    isNormalUser = true;
    createHome = false;
    group = "remotebuild";
    # TODO sops
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDojvMKsiyDurOwJ9pNm0gjPo/zTljdurFMt3O041Nry root@nixos"
    ];
  };
  users.groups.remotebuild = { };

  nix.settings.trusted-users = [ "remotebuild" ];

  services.openssh = {
  	enable = true;
  };

  networking.wireguard.interfaces.wg_bld0 = {
    ips = [ "10.200.0.1/24" ];
    privateKeyFile = config.sops.secrets.buildnet_wireguard_key.path;
  };

}
