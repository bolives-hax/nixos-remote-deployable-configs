{
  sops = {
    # TODO give this a proper name
    defaultSopsFile = "${./..}/secrets/buildserver0.yaml";
    age = {
      # V this is being transferred via nixos-anywhere
      # extra files during the first install procedure
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      generateKey = false;
    };

    secrets = {
      buildnet_wireguard_key = {
        neededForUsers = false;
      };
    };
  };
}
