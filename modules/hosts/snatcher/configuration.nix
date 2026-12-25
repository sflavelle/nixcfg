{ self, inputs, ... }: {

  flake.nixosModules.snatcherConfig = { config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      self.nixosModules.snatcherHardware
    ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "acpi=force" "apm=power_off" ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "snatcher"; # Define your hostname.
  networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.firewall.allowedTCPPorts = [
    config.home-manager.users.lily.services.pc-pulse.settings.port
    ];

  # Enable networking
  networking.networkmanager.enable = true;

  services.journald.upload.enable = true;
  services.journald.upload.settings.Upload.URL = "http://10.20.0.99:9428/insert/journald";

  # Set your time zone.
  time.timeZone = "Australia/Melbourne";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_AU.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_AU.UTF-8";
    LC_IDENTIFICATION = "en_AU.UTF-8";
    LC_MEASUREMENT = "en_AU.UTF-8";
    LC_MONETARY = "en_AU.UTF-8";
    LC_NAME = "en_AU.UTF-8";
    LC_NUMERIC = "en_AU.UTF-8";
    LC_PAPER = "en_AU.UTF-8";
    LC_TELEPHONE = "en_AU.UTF-8";
    LC_TIME = "en_AU.UTF-8";
  };

  hardware.opentabletdriver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.noctalia-greeter.enable = true;
  services.displayManager.defaultSession = "umbriel";
  services.desktopManager.plasma6.enable = true;
  programs.umbriel.enable = true;

  services.hardware.openrgb.enable = true;

  services.udev.packages = [
    pkgs.quark-goldleaf
    pkgs.oversteer
    ];
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c261", RUN+="${pkgs.usb-modeswitch}/bin/usb_modeswitch -v 046d -p c261 -m 01 -r 01 -C 03 -M '0f00010142'"
  '';

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "au";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."lily".extraGroups = ["docker" "render"];
  users.users."lily".packages = with pkgs; [
    pipeweaver
    calibre
    rclone
    (python313Packages.beets.override {
      pluginOverrides = {
        bandcamp = {
          enable = true;
          propagatedBuildInputs = [ python313Packages.beetcamp ];
        };
      };
    })
    # inputs.audiocpp.packages.x86_64-linux.rocm
    krita

    hydrus

    oversteer

    olympus

    # lmstudio

  ];
  hardware.new-lg4ff.enable = true;

  home-manager.users.lily = {
    systemd.user.services.ap-worlds-sync = {
      Unit.Description = "Sync Archipelago custom worlds from ndc-files";
      Service.Type = "oneshot";
      Service.ExecStart = "${pkgs.rclone}/bin/rclone copy %h/AP/custom_worlds ndc-files:/ndcap/Worlds --transfers 8";
    };
    systemd.user.timers.ap-worlds-sync = {
      Unit.Description = "Archipelago worlds sync: on-boot + hourly";
      Timer.OnBootSec = "2min";
      Timer.OnUnitActiveSec = "1h";
      Install.WantedBy = [ "timers.target" ];
    };

    programs.rclone = {
      enable = true;
      remotes = {
        hermes = {
          config = {
            type = "sftp";
            host = "10.20.0.98";
            user = "hermes";
            key_file = "/home/lily/.ssh/id_ed25519";
            # pacer-min-sleep = "0.01ms";
          };
          mounts."/" = {
            enable = true;
            mountPoint = "${config.home-manager.users.lily.home.homeDirectory}/mnt/hermes";
            options = {
              vfs-cache-mode = "full";
              vfs-cache-max-size = "1G";
              vfs-cache-max-age = "168h";
              attr-timeout = "5m";
              dir-cache-time = "1m";
            };
          };
          secrets = {
            pass = config.age.secrets.rclone-hermes.path;
          };
        };
      };
    };

  };

  hardware.amdgpu.opencl.enable = true;
  programs.gamemode.enable = true;

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vscodium-fhs nixfmt
    SDL2 glew
    iloader
  ];
  services.usbmuxd.enable = true;

  virtualisation.docker.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
  };

  services.wivrn = {
    enable = true;
    autoStart = true;
    highPriority = true;
    steam.enable = true;
    steam.importOXRRuntimes = true;

  };

  programs.obs-studio.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

  };
}
