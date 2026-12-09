{ self, inputs, ... }: {

  flake.nixosModules.homestarQuirks = { config, pkgs, lib, ... }:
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

    environment.variables.ALSA_CONFIG_UCM2 = lib.mkForce "${ucmConf}/share/alsa/ucm2";
    services.pipewire.extraConfig = {
      pipewire."20-upmix".stream.properties = {
        "channelmix.upmix" = true;
        "channelmix.upmix-method" = "simple";
      };
      client."20-upmix".stream.properties = {
        "channelmix.upmix" = true;
        "channelmix.upmix-method" = "simple";
      };
    };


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

  };

}
