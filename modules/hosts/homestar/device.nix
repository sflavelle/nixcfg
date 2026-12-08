{ self, inputs, ... }: {

  flake.nixosModules.homestarDevice = { config, pkgs, lib, ... }: {
    # Everything SoC/board-generic comes from the existing trogdor family:
    # kernel (v6.5 pin), sc7180*.dtb glob for the kpart, redistributable firmware,
    # modem quirk, mobile.system.type = "depthcharge".
    imports = [ "${inputs.mobile-nixos}/devices/families/mainline-chromeos-sc7180" ];

    nixpkgs.hostPlatform = "aarch64-linux";
    nixpkgs.config.allowUnfree = true; # sc7180-trogdor modem firmware (Wi-Fi init)

    mobile.device.name = "lenovo-homestar";
    mobile.device.identity = {
      name = "IdeaPad Duet 5 (13\")";
      manufacturer = "Lenovo";
    };
    mobile.device.supportLevel = "best-effort";

    mobile.hardware = {
      # 8 GB SKU (zram0 sized 5.7G); drop to 4096 for a 4 GB unit.
      ram = 8 * 1024;
      # Landscape. Same panel as lenovo-wormdingler (samsung,atna33xc20).
      screen = { width = 1920; height = 1080; };
    };

    # README of the family: Wi-Fi needs the modem initialised, and that firmware
    # is not redistributable. Build fetches a ChromeOS recovery image (one-off).
    hardware.firmware = [ pkgs.chromeos-sc7180-unredistributable-firmware ];
  };

}
