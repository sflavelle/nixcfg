{ self, inputs, ... }: {

  flake.nixosModules.snatcherUmbriel = { config, pkgs, ... }:

  {
    home-manager.users.lily.programs.umbriel.settings = {
            environment = {
                PROTON_ENABLE_WAYLAND = "1";
                DXVK_HDR = "1";
            };
            include.files = [
              "${config.programs.umbriel.package}/share/umbriel/effects/border/audio/effect.toml"
            ];
            general.autostart = [
            ];
            input.x11_input_allow = true;
            input.touch = {
                enabled = true;
                map_to_output = "Graphica Computer HD Display Unknown";
            };
            output = {
                "Philips Consumer Electronics Company PHL 216V6 ZV01929011836" = { # Rightmost
                    scale = 1;
                    position = [ 7040 0 ];
                    mode = "1920x1080";
                };
                "Lenovo Group Limited R45w-30 UPP07HR8" = { # Primary
                    scale = 1.0;
                    tearing = true;
                    vrr = "always";
                    hdr = "auto";
                    focus_at_startup = true;
                    position = [ 1920 0 ];
                    mode = "5120x1440@165";
                    layout = {
                        # extent_presets = [ 0.25 0.333 0.5 0.667 0.75 ];
                        scrolling.default_extent_fraction = 0.25;
                    };
                };
                "Microstep MSI G24C6 0x00000243" = { # Leftmost
                    scale = 1;
                    position = [ 0 0 ];
                    mode = "1920x1080@60";
                };
                "Graphica Computer HD Display Unknown" = { # Mini Display
                    scale = 1; # 1 is just a touch too small :(
                    position = [ 2480 1440 ];
                    mode = "1920x720";
                    vrr = "always";
                };
                "Microstep MSI MAG161V AA1H010800607" = { # Portable Monitor
                  scale = 1;
                  position = [ 0 1080 ];
                  mode = "1920x1080";
                };
            };
            workspace = [
                {
                    name = "Browser";
                    home_output = "Lenovo Group Limited R45w-30 UPP07HR8";
                    # layout.mode = "master";
                    # layout.master.position = "center";
                }
                {
                    name = "Chat";
                    home_output = "Microstep MSI G24C6 0x00000243";
                    # layout.mode = "dwindle";
                }
                {
                    name = "Games";
                    home_output = "Lenovo Group Limited R45w-30 UPP07HR8";
                }
                {
                    name = "Work";
                    home_output = "Lenovo Group Limited R45w-30 UPP07HR8";
                }
                {
                    name = "Sysmon";
                    home_output = "Microstep MSI MAG161V AA1H010800607";
                    layout.mode = "dwindle";
                }
                {
                    name = "Utils";
                    home_output = "Microstep MSI MAG161V AA1H010800607";
                    # layout.mode = "dwindle";
                }
                {
                    name = "Media";
                    home_output = "Philips Consumer Electronics Company PHL 216V6 ZV01929011836";
                    layout.mode = "dwindle";
                }
                {
                    name = "Dashboard";
                    home_output = "Philips Consumer Electronics Company PHL 216V6 ZV01929011836";
                    layout.mode = "master";
                }
            ];
            scratchpad = [
              {
                name = "archipelago";
                spawn_when_empty = "alacritty /home/lily/AP/ArchipelagoLite/aplite";
                hide_when_empty = true;
                layout.mode = "scrolling";
              }
            ];
            window_rule = [
                {
                    match.app_id = "(discord|Dorion|fluxer|element|telegram)";
                    default_workspace = "Chat";
                    default_scrolling_column = "chat";
                    default_column_display = "tabbed";
                }
                {
                    match.app_id = "(mpv|vacuumtube)";
                    default_workspace = "Media";
                    default_maximize_to_edges = true;
                }
                {
                    match.app_id = "(feishin)";
                    default_scratchpad = "music";
                    border_effect = "audio";
                    default_maximize_to_edges = true;
                }
                {
                    match.app_id = "(com.bitwig.BitwigStudio)";
                    default_workspace = "Work";
                    border_effect = "audio";
                    default_maximize_to_edges = true;
                }
                {
                    match.app_id = "^(steam_proton|steam_app.*|.?zdoom|sm64.+|com.twilitrealm.dusk|savagewind)$";
                    default_floating = false;
                    default_fullscreen = true;
                    default_workspace = "Games";
                }
                {
                    match.app_id = "^(DK64|BlastCorps)Recompiled$";
                    default_floating = false;
                    default_fullscreen = true;
                    default_workspace = "Games";
                }
                {
                    match.app_id = "^(steam|net.lutris.Lutris)$";
                    match.title = "^(Steam|Lutris)$";
                    default_floating = false;
                    default_scrolling_column = "launchers";
                    default_column_display = "tabbed";
                    default_workspace = "Games";
                }
                {
                    match.content_type = "game";
                    default_floating = false;
                    default_fullscreen = true;
                    default_workspace = "Games";
                }
                {
                    match.xdg_tag = "proton-game";
                    default_floating = false;
                    default_fullscreen = true;
                    default_workspace = "Games";
                }
                {
                    match.app_id = "localsend_app";
                    default_workspace = "Utils";
                    default_scrolling_extent_px = 600;
                }
                {
                  match.app_id = "^(helium|chromium|zen|firefox)$";
                  default_scrolling_extent = 0.5;
                  default_workspace = "Browser";
                }
                {
                  match.app_id = "^zen$";
                  match.title = "Little Zen$";
                  default_scrolling_extent = 0.25;
                }
                {
                    match.app_id = "ArchipelagoLauncher";
                    default_scratchpad = "archipelago";
                }
            ];
            keybinds = {
              "Mod+G" = "scratchpad-toggle archipelago";
              "Mod+Shift+G" = "window-toggle-scratchpad archipelago";
            };
        };
    };
}
