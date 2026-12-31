{
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [
    ./fonts.nix
    ./graphics-and-gaming.nix
    ./hardware-configuration.nix
    ./sops.nix
    ./udev.nix
    ./users.nix
    ./virtual-camera.nix

    ../common/global
    ../common/users/omareloui

    ../common/optional/asusd.nix
    ../common/optional/backup.nix
    ../common/optional/bluetooth.nix
    ../common/optional/boot.nix
    ../common/optional/btrfs-balance.nix
    ../common/optional/console.nix
    ../common/optional/cron.nix
    ../common/optional/displaymanager.nix
    ../common/optional/esp.nix
    ../common/optional/gaming.nix
    ../common/optional/gpg.nix
    ../common/optional/gvfs.nix
    ../common/optional/hardware.nix
    ../common/optional/homelab
    ../common/optional/hyprland.nix
    ../common/optional/mtr.nix
    ../common/optional/pipewire.nix
    ../common/optional/polkit.nix
    ../common/optional/printing.nix
    ../common/optional/qmk.nix
    ../common/optional/udisk.nix
    ../common/optional/virtualisation.nix
    ../common/optional/xdg.nix
    ../common/optional/xserver.nix
  ];

  environment = {
    etc =
      lib.mapAttrs' (name: value: {
        name = "nix/path/${name}";
        value.source = value.flake;
      })
      config.nix.registry;

    systemPackages = with pkgs; [
      git
      neovim
      home-manager
    ];

    variables = {EDITOR = "nvim";};
    sessionVariables = {
      WLR_NO_HARDWARE_CURSORS = "1";
      NIXOS_OZONE_WL = "1";
    };
  };

  networking = {
    hostName = "nyx";
    networkmanager.enable = true;
  };

  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05";
}
