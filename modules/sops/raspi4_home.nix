{
  sops = {
    # TODO give this a proper name
    defaultSopsFile = "${./../..}/secrets/raspi4_home.yaml";
    age = {
      # V this is being transferred via nixos-anywhere
      # extra files during the first install procedure
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      generateKey = false;
    };
  };

}
