{ self, inputs, ... }: {

  imports = [
    inputs.flake-parts.flakeModules.easyOverlay
  ];

  perSystem = { config, pkgs, ... }: {
    overlayAttrs = {
      inherit (config.packages) vacuumtube;
    };
  };

  flake.nixosModules.commonSetup = { pkgs, lib, self', ... }: {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.agenix.nixosModules.default
      ];

      age = {
        secrets = {
          rclone-ndcfiles = {
            file = ../../secrets/rclone-ndcfiles.age;
            owner = "lily";
            group = "users";
            mode = "770";
          };
          rclone-hermes = {
            file = ../../secrets/rclone-hermes.age;
            owner = "lily";
            group = "users";
            mode = "770";
          };
        };
      };

      nix.settings.experimental-features = [ "nix-command" "flakes" ];
      nixpkgs.overlays = [
        inputs.helium.overlays.default
      ];

      services.resolved.enable = true;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = { inherit inputs; };
      };

      environment.systemPackages = with pkgs; [
        blanket
        dbeaver-bin
        feishin music-assistant-desktop
        audacity
        gimp inkscape
        libreoffice
        pwvucontrol

        # mini tools
        mousam gitte

        # cli tools
        gnumake gcc cmake
        git diffnav
        aria2
        wget
        bat
        duf
        dust
        edir
        eza
        fastfetch
        fd ripgrep
        fzf
        file
        yt-dlp
        helix
        inxi witr
        pciutils usbutils mesa-demos vulkan-tools bluez
        dmidecode hddtemp smartmontools ddcutil
        iotop btop
        mpv sendspin-go
        (pkgs.callPackage ../../pkgs/vacuumtube.nix {})
        (pkgs.callPackage ../../pkgs/neo.nix {})
        rclone
        trash-cli playerctl
        tree
        unrar unzip _7zz
        rar zip
        imagemagick ffmpeg
        jq yq
        wl-clipboard-rs wtype
        inputs.nix-converter.packages.${pkgs.stdenv.hostPlatform.system}.default

        vivaldi vivaldi-ffmpeg-codecs
        inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
        inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
        self.packages.${pkgs.stdenv.hostPlatform.system}.neuAlacritty
        helium

        # voxtype voxtype-vulkan
        netbird
        zoxide
        yazi
        oh-my-posh

        nodejs_26

        python314 python314Packages.requests libb2
        python314Packages.yt-dlp-ejs
        pipx uv

        syncthing

        steam-run
        wine
        winePackages.yabridge

        game-devices-udev-rules

        waydroid-helper
        gsettings-desktop-schemas glib
      ];

      services.openssh.enable = true;
      services.flatpak.enable = true;
      services.gvfs.enable = true;

      services.tailscale = {
        enable = true;
        useRoutingFeatures = "both";
        openFirewall = true;
      };

      programs.fish.enable = true;
      programs.zsh.enable = true;

      programs.localsend = {
        enable = true; openFirewall = true;
      };

      programs.kdeconnect = {
        enable = true;
        openFirewall = true;
      };

      programs.xonsh = {
        enable = true;
        extraPackages = ps: with ps; [ numpy ps.requests ps.pip ];
      };

      virtualisation.waydroid.enable = true;

  };
}
