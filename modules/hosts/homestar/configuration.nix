{ self, inputs, ... }: {

  flake.nixosModules.homestarConfig = { config, pkgs, lib, ... }:
  let
    # homestar drives four speakers off one PCM; upstream assumes two.
    ucmConf = pkgs.alsa-ucm-conf.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        substituteInPlace \
          $out/share/alsa/ucm2/Qualcomm/sc7180/rt5682-max98357a/HiFi.conf \
          --replace-fail 'PlaybackChannels 2' 'PlaybackChannels 4'
      '';
    });
  in {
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

    environment.variables.ALSA_CONFIG_UCM2 = lib.mkForce "${ucmConf}/share/alsa/ucm2";

    # ---------------------------------------------------------------------
    # Keeping the kernel partition in step with the system.
    #
    # depthcharge boots whatever sits in the ChromeOS KERN partition, and that
    # kpart carries the kernel *and* the stage-1 initrd. mobile-nixos installs
    # nothing there (modules/bootloader.nix says as much), so without this
    # service a rebuild leaves the device booting yesterday's kernel. There is
    # no A/B slot on this layout: a bad kpart means booting the USB stick and
    # restoring p1 from the backup on Snatcher.
    #
    # The stamp makes it a no-op unless the kpart derivation actually changed.
    # ---------------------------------------------------------------------
    systemd.services.update-kpart = {
      description = "Write the mobile-nixos kpart to the ChromeOS kernel partition";
      wantedBy = [ "multi-user.target" ];
      after = [ "local-fs.target" ];
      path = [ pkgs.coreutils pkgs.gnugrep pkgs.util-linux pkgs.vboot-utils ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        set -eu
        part=$(readlink -f /dev/disk/by-partlabel/pmOS_kernel)
        stamp=/var/lib/homestar-kpart
        want=${config.mobile.outputs.depthcharge.kpart}
        limit=$(( 128 * 1024 * 1024 ))

        if [ ! -e "$part" ]; then
          echo "update-kpart: no kernel partition found, nothing to do"
          exit 0
        fi
        if [ "$(cat "$stamp" 2>/dev/null || true)" = "$want" ]; then
          exit 0
        fi

        size=$(stat -c%s "$want")
        if [ "$size" -gt "$limit" ]; then
          echo "update-kpart: $want is $size bytes, larger than the 128 MiB partition" >&2
          exit 1
        fi

        disk=$(lsblk -no PKNAME "$part" | head -n1)
        echo "update-kpart: writing $size bytes to $part"
        dd if="$want" of="$part" bs=1M conv=fsync
        cgpt add -i 1 -P 15 -T 5 -S 1 "/dev/$disk"
        echo "$want" > "$stamp"
      '';
    };

    # ---------------------------------------------------------------------
    # mobile's stage-1 auto_resize.rb did not fire on the first install: the
    # root filesystem stayed at the 2.4 GB image size on a 116 GB partition
    # (resize_inode was present, so the filesystem was growable). A re-dd of
    # rootfs.img reproduces that, so grow it here instead of by hand from the
    # USB stick.
    # ---------------------------------------------------------------------
    systemd.services.grow-root = {
      description = "Grow / to fill its partition";
      wantedBy = [ "multi-user.target" ];
      after = [ "local-fs.target" ];
      path = [ pkgs.e2fsprogs pkgs.gawk pkgs.util-linux ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        set -eu
        dev=$(readlink -f "$(findmnt -no SOURCE /)")
        part_bytes=$(( $(cat "/sys/class/block/$(basename "$dev")/size") * 512 ))
        fs_bytes=$(dumpe2fs -h "$dev" 2>/dev/null | awk '
          /^Block count:/ { c = $3 }
          /^Block size:/  { s = $3 }
          END { if (c && s) print c * s }')

        [ -n "''${fs_bytes:-}" ] || exit 0
        if [ "$fs_bytes" -lt "$(( part_bytes - 8192 ))" ]; then
          echo "grow-root: $dev $fs_bytes -> $part_bytes bytes"
          resize2fs "$dev"
        fi
      '';
    };

    system.stateVersion = "26.05";
  };

}
