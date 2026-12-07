{ self, inputs, ... }: {

  flake.nixosModules.homestarConfig = { config, pkgs, lib, ... }: {
    networking.hostName = "homestar";
    networking.networkmanager.enable = true;

    time.timeZone = "Australia/Melbourne";
    i18n.defaultLocale = "en_AU.UTF-8";

    users.users.lily = {
      isNormalUser = true;
      description = "Lily Flavelle";
      extraGroups = [ "wheel" "networkmanager" "input" "audio" "video" ];
    };
    services.openssh.enable = true;

    # Audio: rt5682 codec + max98360a amps; UCM profile ships with alsa-ucm-conf.
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    environment.systemPackages = with pkgs; [
      vboot-utils # cgpt / futility, needed to poke the kernel partition
      alsa-ucm-conf
      iw
      usbutils
      pciutils
    ];

    services.iio-sensor-proxy.enable = true; # accelerometer / rotation
    zramSwap.enable = true;                  # 8 GB is tight once a desktop runs

    # mobile-nixos finds root by filesystem label from this, not by partition name.
    fileSystems."/" = {
      device = "/dev/disk/by-label/NIXOS_SYSTEM";
      fsType = "ext4";
    };

    system.stateVersion = "26.05";
  };

}
