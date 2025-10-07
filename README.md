

## setting up sops-nix


While I will leave it up to you to decide when and when it isn't
a good/bad practice to keep any form of private key/"secret" on the machine you
deploy from. There are times when it may be desirable to do so.

For example in my case I need to spin up a build and test server from time to time. In this case
its cool to

- have services such as  sshd / wireguard / etc etc respond with a known and trusted key without having to manually verify it

- not having to re-encrypt various other secrets be it API keys, dunno database/imap|smtp passwords every time such a host is deployed again

Instead I like the idea of being able to deploy my stuff to whatever (temp/test/demo) system I come across but have it already initialized with the correct keys so that it feels as if I simply "spun it up" (ofc ignoring the loss
of any filesystem state not tracked by nix) 

To do this I'm using [Mic92's sops-nix](https://github.com/Mic92/sops-nix.git). To keep things simple I wont go into detail on what sops-nix can do but let me tell you: "A LOT!" (no PQC yet though). 

### setting up the hostkey

In this simple setup I will instruct sops-nix to simply work with age -> ed25519 keys which you conveniently can obtain via `ssh-keygen -t ed25519`. 

Lets procedd with the assumption that you placed the newly generated key into `/tmp/sk_ed25519` and that you
have [pass](https://www.passwordstore.org/) installed via either `nix shell -p pass` or [(TODO ](https://to.do).

To save the hostkey within pass (leveraging of gpg encryption) you first need to initialize `pass` if you haven't done so already. Pass requires you to have a suitable gpg key. You can see your available keys using `gpg --list-keys` and if you don't have one yet you can run `gpg --full-gen-key`. (the end of the article focuses more on pass if you are interested)

With pass now initialized if it wasn't before running `cat /tmp/sk_ed25519 | pass insert -m buildserver0_ed25519_hostkey` should work without any issues. I chose the slot/path/selector `buildserver0_ed25519_hostkey` but you should choose something you can recall at a later time.

### deploying the host key 

Now to be able to actually make proper use of the key we just generated within sops we need to ensure that it gets placed onto our remote host during the install first. I will configure sops to check at `/etc/ssh/ssh_host_ed25519_key` but to reduce the risk of whomever is reading to run into mistakes quite early on which can be confusing Ill first explain this part:

In my setup the way a lot of this works is trough a `.sh` script wrapper ([TODO bl0v3_installer_modules/setup.sh.nix](/etc/ssh/ssh_host_ed25519_key deploy)) which can build a script when used with the `--first-install` runs a previously constructed [nixos-anywhere](https://github.com/nix-community/nixos-anywhere) command. Of special interest is the following section:

```sh
# Create a temporary directory
temp=$(mktemp -d)

# Function to cleanup temporary directory on exit
cleanup() {
  rm -rf "$temp"
}
trap cleanup EXIT

# Create the directory where sshd expects to find the host keys
install -d -m755 "$temp/etc/ssh"

# Decrypt your private key from the password store and copy it to the temporary directory
pass  > "$temp/etc/ssh/ssh_host_ed25519_key"

# Set the correct permissions so sshd will accept the key
chmod 600 "$temp/etc/ssh/ssh_host_ed25519_key"
```

thus when the `.sh` file would be run via either `nix run <flake path>#<attribute>` or `nix build` followed by `./bin/result/setup.sh` the path at `$temp/etc/ssh/ssh_host_ed25519_key` would have the key in its decrypted formfor the lifetime of this script. Thus a path such as`/tmp/tmp.meTJkG8yDj/etc/ssh/ssh_host_ed25519_key` could hold it shortly before `nixos-anywhere` will be invoked with the `extra-files` diretive as of:

```sh
cmd+=("--extra-files" "$temp")
```

which ensures what `$temp` points to will make it onto our remote hosts `/etc/ssh/ssh_host_ed25519_key`. Its equivalent to running something like `scp /tmp/tmp.meTJkG8yDj/etc/ssh/ssh_host_ed25519_key root@1.2.3.4:/etc/ssh/ssh_host_ed25519_key`

#### making sops aware of the host key

With the host key destined for the remote host now actually being there as well, we can make sops aware of it. In my case I put the following into [TODO modules/sops.nix](l):

```nix
{
  sops = {

    age = {
      # V this is being transferred via nixos-anywhere
      # extra files during the first install procedure
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      generateKey = false;
    };

    #defaultSopsFile = ...;
    # secrets = { ..... };
  };
}
```

of most relevance is `sops.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];` . Toggeling off `generateKey` however serves no real purpose excpet making it clear that its not being used.

While during deployment nixos-anywhere-\>sops would print out the age public key generated from the `ssh_host_ed25519_key` proceeding with the public key already being known makes things easier. To obtain it running `nix-shell -p ssh-to-age --run 'cat /path/to/ssh_host_ed25519_key.pub | ssh-to-age` gives the desired result (note its using the `.pub` this time which came from `ssh-keygen -t ed25519` but you could ofc re-derive it `nix-shell -p ssh-to-age --run 'ssh-keygen  -f /path/to/privkey  -y | ssh-to-age'`). Now we can create `.sops.yaml` the in root of our flake directory. The contents of mine look like this:

```yaml
# This example uses YAML anchors which allows reuse of multiple keys 
# without having to repeat yourself.
# Also see https://github.com/Mic92/dotfiles/blob/d6114726d859df36ccaa32891c4963ae5717ef7f/nixos/.sops.yaml
# for a more complex example.
keys:
  - &admin_flan age13mr5paguyuh77nt5wdtd50v403edd833r540nssepfd8lnknc3cq7407px
  - &buildserver0 age13wknaa478k0tpane8vrxwjpca9nr00zvly6sqfk23rxf3tvgyqhqmg2xz4
creation_rules:
  - path_regex: secrets/[^/]+\.(yaml|json|env|ini)$
    key_groups:
    - age:
      - *admin_flan
      - *buildserver0
```

You probably noticed that under `keys:` there is actually a second key I didn't talk about yet which is `- &admin_flan age13mr5paguyuh77nt5wdtd50v403edd833r540nssepfd8lnknc3cq7407px`. The reason its there is so that im able to decrypt secrets myself. Its the key blonging to the machine I run the deploy process from ( while technically seen not needed we have the remote machines hostkey privatekey saved in `pass` from previously ... it is still more convenient , adds a tiny bit of redundancy and serves to make this sops demo/showcase resemble real world use a tiny bit more)

While you can read up on the function of the other fields in the sops guide the quick breakdown is
- `creation_rules:`'s `path_regex` `age` `key_groups` inform sops that `secrets/[^/]+\.(yaml|json|env|ini)` so any file in the flake dirs `./secerts/` whichs filename is ending with these specific filetype identifiers is to be targetted by the `key_groups` =\> can be decrypted by both `admin_flan` and `buildserver0`

#### adding secrets to sops

Only now that `.sops.yaml` is properly initialized we can run commands such as `nix-shell -p sops --run "sops secrets/buildserver0.yaml"`. This will let you create an encrypted yaml file in which you can set various entries which you can then access from your `flake.nix` ,`configuration.nix` ...etc... file in the same directory.  While you can also make it a .yaml and sops even supports raw files for my needs (simple short printable/base64 encoded keys) its enough. Of course you can also have multiple files but I will keep it simple.

For now I will just add a single line 

```yaml
buildnet_wireguard_key: qLzi3SRQv/euR5ClIGzn/PaAU6HbzV9vILZ9gQbIGmI=` 
```

which contains a wireguard key obtained from running `nix-shell -p wireguard-tools --run "wg genkey"nix-shell -p wireguard-tools --run "wg genkey"`.

**TODO Important** Whenever you make choices to .sops.yaml like adding removing or changing a key you have to run `nix-shell -p sops --run "sops updatekeys secrets/buildserver0.yaml"`
adjusted for your secret path! Otherwise you won't be able to read the secret with the newly added/removed key

**TODO warning**
Also you should avoid **TODO: (how despite :r)** copying secrets and and out from your system clipboard as apparently any application can access that and even some random tab in your webbrowser. 

now to finish up sops configuration I'll point the previously mentioned  sops-nix's `sops.defaultSopsFile` option from my `modules/sops.nix` to `sops.defaultSopsFile` = `"${./.}secrets/buildserver0.yaml";`; And I will according to what we wrote into `secrets/buildserver0.yaml` itself set `sops.secrets` like

```nix
{
  sops = {
    # ....
    # stuff from b4
    # ....

    secrets = {
      #from .sops.yaml
       buildnet_wireguard_key = {
        # V set when the secret needs to be present at user creation like a users password or
        # stuff related to a users ssh settings/creds/...
        #neededForUsers = true;
      };
    };
  };
}
```

***TODO Tip** you can always check a encrypted sops yaml files contents like secrets/buildserver0.yaml **Despite** it not being decrypted. You just can't see the actual secrets  only the variable names holding/binding the secret.

NAnd now we can use the secret exposed via (in this case `config.sops.secrets.buildnet_wireguard_key.path`) which would for my wireguard key look something like this:

```nix
  networking.wireguard.interfaces.wg_bld0 = {
    ips = [ "10.124.0.1/24" ];
    privateKeyFile = config.sops.secrets.buildnet_wireguard_key.path;
  };
```

## Notes on PQC | alternatives to sops-nix

While right now and seemingly at least for the next 10-15 years according to many experts takes breaking algorithms such
as RSA and ECC isn't feasible. Though while thats still quite far into the future and you likely have other problems you should rather take care of ... [harvest now decrypt later](https://en.wikipedia.org/wiki/Harvest_now,_decrypt_later) may still be a thing to keep in mind. The [Kyber](https://en.wikipedia.org/wiki/Kyber) key encapsulation mehchanism would provide resistance to attacks trying to leverage of quantum compute resources but sadly its far from wirely implemented still.

While its only a question of time till we can actually make use of it widely gpg does already support it using
[my curde nixpkgs overlay](https://github.com/bolives-hax/gpg2-PQC-nixpkgs-overlay) for example. Thus `pass` also supports it and [krops](https://cgit.krebsco.de/krops/about/) should **TODO: check** do so too. 

if you do the following

```nix
{
#...
  packages.x86_64-linux.pass = pkgs.pass.override {
    gnupg = pqc_gnupg;
  };
# ...
}
```

Note: this assumes that `pqc.gnupg` provides a `gnupg` package which upon running `gpg --version` shows sth like:
```
Supported algorithms:
Pubkey: RSA, Kyber, ELG, DSA, ECDH, ECDSA, EDDSA
Cipher: IDEA, 3DES, CAST5, BLOWFISH, AES, AES192, AES256, TWOFISH,
        CAMELLIA128, CAMELLIA192, CAMELLIA256
Hash: SHA1, RIPEMD160, SHA256, SHA384, SHA512, SHA224
Compression: Uncompressed, ZIP, ZLIB, BZIP2
```
(Notice the Kyber)

So running `gpg --full-gen-key`  should worok when prompted with

```
Please select what kind of key you want:
   (1) RSA and RSA
   (2) DSA and Elgamal
   (3) DSA (sign only)
   (4) RSA (sign only)
   (9) ECC (sign and encrypt) *default*
  (10) ECC (sign only)
  (14) Existing key from card
  (16) ECC and Kyber
```

choose 16 and then follow trough the remaining dialouge (i chose `(2) Kyber 1024` as for the variant in the next dialogue. I'd recommend entering an email (can be imaginary ofc) or omit it and use other identifiers such as the KeyID.

Now you can run list your keys for example using `gpg --list-keys` and consequently run `pass init (your gpg-id_or_email)`.

**TODO:** detailed insturctions on how to use krops and differences to sops

