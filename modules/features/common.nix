{ self, inputs, ... }: {

  imports = [
    inputs.flake-parts.flakeModules.easyOverlay
  ];

  perSystem = { config, pkgs, ... }: {
    overlayAttrs = {
      inherit (config.packages) vacuumtube;
    };
  };

  flake.nixosModules.commonSetup = { config, pkgs, lib, self', ... }:
    let
      # Some of this list has no aarch64 Linux build at all (Steam, Wine, the
      # Chromium forks). Gate them so the same module is importable on the
      # tablet instead of failing the whole host.
      x86 = config.nixpkgs.hostPlatform.system == "x86_64-linux";
    in {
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
          github-token = {
            file = ../../secrets/root.nix-access-tokens-github.age;
          };
        };
      };

      nix.extraOptions = ''
        !include ${config.age.secrets.github-token.path}
      '';


      nix.settings.experimental-features = [ "nix-command" "flakes" ];
      nixpkgs.overlays = lib.optionals x86 [
        inputs.helium.overlays.default
      ];

      services.resolved.enable = true;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = { inherit inputs; };
      };

      fonts.packages = with pkgs; [
        nerd-fonts.bigblue-terminal
        nerd-fonts._0xproto
        nerd-fonts.adwaita-mono
        nerd-fonts.caskaydia-cove
        nerd-fonts.shure-tech-mono
      ];

      environment.systemPackages = with pkgs; [
        blanket
        audacity
        gimp inkscape
        pwvucontrol
        fluxer-bin
        ladybird
        font-manager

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
        unzip _7zz
        zip
        imagemagick ffmpeg
        jq yq
        wl-clipboard-rs wtype
        inputs.nix-converter.packages.${pkgs.stdenv.hostPlatform.system}.default

        inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
        self.packages.${pkgs.stdenv.hostPlatform.system}.neuAlacritty
        self.packages.${pkgs.stdenv.hostPlatform.system}.neuKitty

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

        gsettings-desktop-schemas glib
      ]
      # Binaries with no aarch64 Linux build, plus the gaming/Android-in-a-box
      # stack that assumes x86. Kept off ARM hosts rather than failing the build.
      ++ lib.optionals x86 [
        dbeaver-bin
        feishin music-assistant-desktop

        vivaldi vivaldi-ffmpeg-codecs
        inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
        helium

        libreoffice

        steam-run
        wine wine64
        wine64Packages.yabridge

        game-devices-udev-rules

        waydroid-helper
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

      virtualisation.waydroid.enable = x86;

  };
}
