{ self, inputs, config, ... }: {

  flake.nixosModules.userLily = { pkgs, lib, config, ... }: let
    primEmail = "me@neurario.com";
    # Discord and its Vencord patch have no aarch64 Linux build.
    x86 = config.nixpkgs.hostPlatform.system == "x86_64-linux";

  in {
    users.users."lily" = {
      isNormalUser = true;
      description = "Lily Flavelle";
      extraGroups = [ "networkmanager" "wheel" "input" "uinput" "audio" ];
      shell = pkgs.fish;
      linger = true;
      packages = with pkgs; [
        rclone
        # materialgram
        imhex
        bitwarden-cli
      ] ++ lib.optionals x86 [
        discord
      ];
    };

    home-manager.sharedModules = [
      inputs.nixcord.homeModules.nixcord
      inputs.nixvim.homeModules.nixvim
      ../../../opts/pc-pulse.nix
    ];

    home-manager.users.lily = {
      home = {
        username = "lily";
        homeDirectory = "/home/lily";
        stateVersion = "26.05";
      };

      home.packages = with pkgs; [
        tuisky
      ];

      systemd.user.sessionVariables = {
        EDITOR = "hx";
      };

      services.pc-pulse = {
        enable = true;
        settings = let
          hostname = config.networking.hostName;
          in {
          id = hostname;
          name = hostname;
          bind = "0.0.0.0";
          port = 8752;
          token = "gaGQwQI+Czei43EySLRWYg==";

          # The executable is in the immutable Nix store, so disable self-updates.
          auto_update = false;
          update_repo = "";
        };
      };

      # Discord has no aarch64 Linux build, and nixcord patches its package.
      programs.nixcord = lib.mkIf x86 {
        enable = true;
        discord.enable = true;
        discord.electron.enable = true;
        config.useQuickCss = true;
      };

      programs.zsh = {
        enable = true;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        historySubstringSearch.enable = true;
        shellAliases = let
            eza = lib.getExe pkgs.eza;
          in {
            ls = eza;
            ll = "${eza} -l";
            cat = lib.getExe pkgs.bat;
            helix = "hx";
            tldr = lib.getExe pkgs.tealdeer;
          };
        antidote = {
          enable = true;
          plugins = [''
            ohmyzsh/ohmyzsh
            unixorn/fzf-zsh-plugin
          '']; # explanation of "path:..." and other options explained in Antidote README.
        };
        initContent = let
            confOmp = ./posh.yaml;
          in lib.mkOrder 1200 ''
          eval ''$(${lib.getExe pkgs.zoxide} init --cmd cd zsh)
          eval ''$(${lib.getExe pkgs.oh-my-posh} init zsh -c ${confOmp} --eval)
        '';
      };

      programs.fish = {
        enable = true;
        shellAliases = let
            eza = lib.getExe pkgs.eza;
          in {
            ls = eza;
            ll = "${eza} -l";
            cat = lib.getExe pkgs.bat;
            helix = "hx";
            tldr = lib.getExe pkgs.tealdeer;
          };
        shellInit = let
            confOmp = ./posh.yaml;
          in ''
          ${lib.getExe pkgs.zoxide} init --cmd cd fish | source
          ${lib.getExe pkgs.oh-my-posh} init fish -c ${confOmp} --eval | source
        '';
      };

      # programs.nushell = {
      #   enable = true;
      #   loadSessionVariables = true;
      #   plugins = with pkgs.nushellPlugins; [
      #     polars query desktop_notifications
      #   ];
      # };

      services.kdeconnect.enable = true;

      programs.git = {
        enable = true;
        settings = {
          user = {
            name = "Lily Flavelle";
            email = primEmail;
          };
          pager.diff = "diffnav";
        };
      };
      programs.gh = {
        enable = true;
        # gitCredentialHelper.enable = true;
      };

      programs.helix = {
        enable = true;
        # defaultEditor = true;
        settings = {
          editor.soft-wrap.enable = true;
        };
      };

      programs.nixvim = {
        enable = true;
        defaultEditor = true;
        vimdiffAlias = true;
        viAlias = true;
        vimAlias = true;
        plugins = {
          lz-n.enable = true; # lazy-loading
          glow = {
            enable = true;
            lazyLoad.settings.ft = "markdown";
          };
          nvim-autopairs.enable = true;
          rainbow.enable = true;
          transparent.enable = true;
        };
      };

      programs.zed-editor = {
        enable = true;
        extraPackages = with pkgs; [
          nixd nil
        ];
      };

      programs.home-manager.enable = true;

      programs.zellij.enable = true;

      programs.rbw = {
        enable = true;
        settings.base_url = "https://vault.neurario.com";
        settings.email = primEmail;
        settings.pinentry = pkgs.pinentry-gnome3;
      };

      programs.yazi = {
        enable = true;
        settings = {
          mgr = {
            ratio = [1 3 4];
          };
        };
        extraPackages = with pkgs; [
          glow
          ouch
        ];
      };

      programs.rclone = {
        enable = true;
        remotes = {
          ndc-files = {
            config = {
              type = "webdav";
              url = "https://files.neurario.com";
              vendor = "owncloud";
              user = "splatsune";
              # pacer-min-sleep = "0.01ms";
            };
            mounts."/" = {
              enable = true;
              mountPoint = "${config.home-manager.users.lily.home.homeDirectory}/mnt/ndc-files";
              options = {
                vfs-cache-mode = "full";
                vfs-cache-max-size = "1G";
                vfs-cache-max-age = "168h";
                attr-timeout = "5m";
                dir-cache-time = "10m";
              };
            };
            secrets = {
              pass = config.age.secrets.rclone-ndcfiles.path;
            };
          };
        };
      };

      programs.gallery-dl = {
        enable = true;
        settings = {
          extractor = {
            base-directory = "~/Pictures/gallery-dl";
          };
          downloader = {
            ytdl.module = "yt-dlp";
          };
        };
      };

      services.syncthing = {
        enable = true;
        tray.enable = true;
      };

      systemd.user.services = {
        sendspin-client = {
          Unit.Description = "Sendspin Audio Receiver Client";
          Service = {
            ExecStart = "${pkgs.callPackage ../../../pkgs/sendspin-rs-cli.nix { }}/bin/sendspin-rs-cli";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };

    };
  };

}
