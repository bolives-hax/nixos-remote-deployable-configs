{ pkgs, ... }: {
	environment.defaultPackages = with pkgs; [
	  nmap
	  tmux
	  neovim
	  rsync
	  wget
	];
}
