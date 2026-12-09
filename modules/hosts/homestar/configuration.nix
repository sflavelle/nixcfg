{ self, inputs, ... }: {

  flake.nixosModules.homestarConfig = { config, pkgs, lib, ... }: {
    networking.hostName = "homestar";
    networking.networkmanager.enable = true;
    networking.nftables.enable = true;

    time.timeZone = "Australia/Melbourne";
    i18n.defaultLocale = "en_AU.UTF-8";

    users.users.lily.extraGroups = [ "wheel" "networkmanager" "input" "audio" "video" ];

    services.openssh.enable = true;
    # Lets `nixos-rebuild --target-host` / `nix copy --to ssh-ng://` work as lily
    # without root: trusted users may import unsigned paths into the daemon store.
    nix.settings.trusted-users = [ "lily" ];

    # Audio: rt5682 codec + max98360a amps; UCM profile ships with alsa-ucm-conf.
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    environment.systemPackages = with pkgs; [
      vboot-utils # cgpt / futility, needed to poke the kernel partition
      e2fsprogs   # dumpe2fs / resize2fs for the grow-root service
      alsa-utils alsa-ucm-conf
      iw
      usbutils
      pciutils

      # Writing / watching on breaks. Phosh pulls squeekboard (on-screen
      # keyboard) and handles rotation; Umbriel is the keyboard-attached
      # alternative. Both show up in the session list.
      gnome-console
      gnome-session
      epiphany
      gnome-text-editor
      celluloid
    ];

    # --- Desktop sessions -------------------------------------------------
    # `services.xserver.desktopManager.phosh` is the supported NixOS path
    # (see mobile-nixos examples/phosh); it wires the session and greeter.
    services.displayManager.phrog.enable = true;
    services.displayManager.phrog.phocConfig."output:eDP-1".scale = 1.75;
    # greetd owns the seat; phosh's own tty1 unit fights it for the VT.
    systemd.services.phosh.wantedBy = lib.mkForce [ ];

    programs.noctalia.enable = true;
    services.desktopManager.phosh = {
      enable = true;
      user = "lily";
      group = "users";
    };
    services.displayManager.defaultSession = "phosh";

    # Needs the `video` group for DRM access; userLily already adds it.
    hardware.sensor.iio.enable = true;   # accelerometer -> rotation

    zramSwap.enable = true;                  # 8 GB is tight once a desktop runs

    # mobile-nixos finds root by filesystem label from this, not by partition name.
    fileSystems."/" = {
      device = "/dev/disk/by-label/NIXOS_SYSTEM";
      fsType = "ext4";
    };

    system.stateVersion = "26.05";
  };

}
