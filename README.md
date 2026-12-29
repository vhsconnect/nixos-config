### Add a machine

```bash
gpg --gen-key
gpg --list-keys
# export as gpg file
gpg --armor --export --output <path.gpg> <public-key>
# then import it on the administrating machine
gpg --import <path.gpg>
# edit to trusted
gpg --edit-key <public-key>
> fpr
> trust
> save
> quit
# finally add the new gpg user to git-crypt
git-crypt add-gpg-user <public-key>

```


### Streamed install
```bash

nix run github:nix-community/nixos-anywhere -- --generate-hardware-config nixos-generate-config ./hardware/generic/hardware-configuration.nix --flake .#generic --target-host root@<ip>

```

### Specialisations
    

```nix
# overrides on top of the machine's config, use lib.mkForce to replace a value
specialisation = {
  public-wifi.configuration.network.profile = lib.mkForce "public";
  battery.configuration.powerManagement.cpuFreqGovernor = lib.mkForce "powersave";
};
```

```bash
sudo nixos-rebuild switch --flake .#<machine>
sudo nixos-rebuild switch --flake .#<machine> --impure --specialisation battery
sudo /nix/var/nix/profiles/system/specialisation/battery/bin/switch-to-configuration test
sudo /nix/var/nix/profiles/system/bin/switch-to-configuration test
sudo nixos-rebuild test --store-path /nix/var/nix/profiles/system --specialisation public-wifi
sudo nixos-rebuild test --store-path /nix/var/nix/profiles/system
# status
cat /etc/network-profile
```

Only one can be active at a time. To combine them, define a third that sets both options, e.g. `public-wifi-battery`.
