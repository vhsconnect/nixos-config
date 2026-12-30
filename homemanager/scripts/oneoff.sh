#! /usr/bin/env nix-shell
#! nix-shell -i zsh -p fzf

export NIXPKGS_ALLOW_UNFREE=1
export NIXPKGS_ALLOW_INSECURE=1

set - euo pipefail

PACK=(calibre
	discord
	dropbox
	gimp
	inkscape
	imagemagick
	datagrip
	k9s
	awscli2
	thunderbird
	insomnia
	bruno
	krita
	minder
	obs-studio
	obsidian
	qbittorrent
	slack
	songrec
	notepad-next
	gromit-mpx
	element-desktop
	spotify
	freetube
	rhythmbox
	freetube
	tdesktop
	filezilla
	gparted
	syncthingtray
	sublime-merge
	sublime3
	teams
	thunderbird
	vscodium
	zoom-us
	zeal
	helix
	lf
	diff-so-fancy
	tig
	nettools
	bundler
	bundix
	newsboat
	ncspot
	awscli2
	libreoffice
)

SEL=$(printf "%s\n" "${PACK[@]}" | fzf)

nix-shell -p "$SEL"
