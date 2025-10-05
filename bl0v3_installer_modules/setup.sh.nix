# net = {addr , gw }
{
  name,
  installerModules,
  passHostKeyIden,
  hasKexec ? true,
}: 
let
in ({config,lib,pkgs,options,nixosImages,...}: let
  	kexecImage = nixosImages.packages.${pkgs.system}.kexec-installer-nixos-unstable {
  	  imports = [
  	  ] ++ installerModules;
  	};

        kexecCmd = lib.optionalString hasKexec
        ''cmd+=("--kexec" "${kexecImage}/nixos-kexec-installer-${pkgs.system}.tar.gz")'';
in {
	# TODO can we do readonly / default above ?!
	config.system.build.oliveInstallerScript = with config.oliveInstaller; pkgs.writeShellScriptBin "setup" ''
  # Usage examples:
  #   ./setup.sh --first-install --remote-host-username ubuntu  ............ other args...
  #   ./setup.sh --rebuild  .....other args...
  #   ./setup.sh --first-install ......other args...         # host defaults to root
  #   ./setup.sh                                       # defaults to --rebuild, host=root

  set -e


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
  pass ${passHostKeyIden} > "$temp/etc/ssh/ssh_host_ed25519_key"

  # Set the correct permissions so sshd will accept the key
  chmod 600 "$temp/etc/ssh/ssh_host_ed25519_key"



  # defaults
  targethostuserusername="${targetHostUsername}"
  cmd=( "${pkgs.nixos-rebuild}/bin/nixos-rebuild" "switch" "--flake" "${./.}#${name}")

  # parse first flag
  case "''${1-}" in
    --first-install)
      cmd=("${pkgs.nix}/bin/nix" "run" "github:nix-community/nixos-anywhere" "--" "--store-paths")
      cmd+=(${config.system.build.diskoScript})
      cmd+=(${config.system.build.toplevel})

      ${kexecCmd}

      cmd+=("--extra-files" "$temp")
      shift
      ;;
    --rebuild)
      shift
      ;;
    *)
      echo assuming --rebuild
      ;;
  esac

  # parse optional --target-host-username argument
  if [ "''${1-}" = "--target-host-username" ]; then
    shift
    if [ -z "''${1-}" ]; then
  	echo -e "please specify --target-host-username <username> ... for example: --target-host-username root"
    	exit 1
    fi
    targethostuserusername="''${1-}"
    shift
  fi


  cmd+=("--target-host" "''${targethostuserusername}@${targetHostAddress}" )

  # remaining args
  cmd+=("$@")

  # Run command with host and any extra args
  exec "''${cmd[@]}"
'';
})
