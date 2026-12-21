{ pkgs, ... }:
let
  checked-hypr =
    src:
    pkgs.runCommand "hypr-config-checked"
      {
        inherit src;
        nativeBuildInputs = [ pkgs.hyprland ];
      }
      ''
        # Validate at build time; fail Home Manager build on config errors.
        export HOME="$TMPDIR"
        export XDG_RUNTIME_DIR="$TMPDIR/runtime"
        mkdir -p "$XDG_RUNTIME_DIR"

        cp -R "$src" "$out"

        # `require("lib.*")` in hyprland.lua resolves via ./lib relative to CWD.
        cd "$out"

        if ! hyprland --verify-config -c "$out/hyprland.lua" > "$TMPDIR/hypr-verify.log" 2>&1; then
          cat "$TMPDIR/hypr-verify.log"
          exit 1
        fi
      '';

  pass-menu = pkgs.writeScriptBin "pass-menu" ''
    #!/usr/bin/env bash

    shopt -s nullglob globstar

    otp=0
    if [[ $1 == "--otp" ]]; then
      otp=1
      shift
    fi

    prefix=''${PASSWORD_STORE_DIR-~/.password-store}
    password_files=( "$prefix"/**/*.gpg )
    password_files=( "''${password_files[@]#"$prefix"/}" )
    password_files=( "''${password_files[@]%.gpg}" )

    prompt="PASS > "
    if [[ $otp -eq 1 ]]; then
      prompt="OTP > "
    fi

    noctalia=${pkgs.noctalia}/bin/noctalia
    password=$(printf '%s\n' "''${password_files[@]}" | "$noctalia" dmenu -p "$prompt")

    [[ -n $password ]] || exit

    notify() { ${pkgs.libnotify}/bin/notify-send -u critical "pass-menu" "$1"; }

    cmd=show
    [[ $otp -eq 1 ]] && cmd=otp

    secret=$(pass "$cmd" "$password" | head -n 1)
    if [[ -z $secret ]]; then
      notify "Failed to decrypt $password"
      exit 1
    fi

    if ! "$noctalia" msg clipboard-copy "$secret" >/dev/null; then
      notify "Failed to copy $password to the clipboard"
      exit 1
    fi

    # Clear after PASSWORD_STORE_CLIP_TIME if the secret is still there.
    (
      sleep "''${PASSWORD_STORE_CLIP_TIME:-45}"
      [[ $("$noctalia" msg clipboard-text) == "$secret" ]] &&
        ${pkgs.wl-clipboard}/bin/wl-copy --clear
    ) </dev/null >/dev/null 2>&1 &
  '';
in
{

  xdg.configFile."hypr".source = checked-hypr ./hypr;

  # Use luciole for portal file dialogs (Chrome save/open, etc.).
  # Overrides the system hyprland-portals.conf (default=hyprland;gtk).
  xdg.configFile."xdg-desktop-portal/hyprland-portals.conf".text = ''
    [preferred]
    default=hyprland;gtk
    org.freedesktop.impl.portal.FileChooser=luciole
  '';

  # Luciole base config (it never writes this file; UI changes go to
  # settings.toml, which overrides it). Hyprland draws no title bars, so let
  # Luciole draw its own frame with close/minimize/maximize buttons.
  # Reference: https://github.com/noctalia-dev/luciole/blob/main/docs/user/configuration.md
  xdg.configFile."luciole/config.toml".source = pkgs.writers.writeTOML "luciole-config.toml" {
    schema_version = 1;
    browser = {
      use_ssd = false;
    };
  };

  programs.noctalia = {
    enable = true;
    package = null;
    checkConfig = true;
    settings = {
      plugins = {
        enabled = [ "kenn/keybind-cheatsheet" ];
        auto_update = "all";
        source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = true;
          }
        ];
      };

      shell = {
        show_close_buttons = true;
        launcher = {
          app_grid = false;
          default_view = "recent";
          show_session_button = true;
          show_settings_button = true;
        };
        panel = {
          launcher_placement = "floating";
          launcher_position = "center";
          clipboard_placement = "floating";
          clipboard_position = "center";
          # Open Control Center (clock calendar, network, volume, ...) next to
          # the clicked bar widget instead of centered on the bar.
          open_near_click_control_center = true;
        };
        screenshot = {
          copy_to_clipboard = true;
          save_to_file = true;
          format = "png";
          annotate = false;
        };

        # Noctalia shell keybinds do not allow Super/Windows.
        # Keep session actions close to old Sway shortcuts as panel-local mnemonics.
        session.actions = [
          {
            action = "lock";
            enabled = true;
            shortcut = "b";
          }
          {
            action = "lock_and_suspend";
            enabled = true;
            shortcut = "s";
          }
          {
            action = "reboot";
            enabled = true;
            shortcut = "o";
          }
          {
            action = "shutdown";
            enabled = true;
            shortcut = "p";
          }
          {
            action = "logout";
            enabled = true;
            shortcut = "q";
          }
        ];
      };

      osd = {
        position = "center";
        scale = 1.5;
        hide_delay_ms = 1800;
        border = true;
        border_width = 2.0;
        offset_x = 0;
        offset_y = 0;
        kinds = {
          # Disable "now playing" OSD popups while keeping other OSDs.
          media = false;
        };
      };

      bar.default = {
        position = "bottom";
        thickness = 44;
        reserve_space = true;
        capsule = true;
        # Full monitor width (default insets 100px from each end).
        margin_ends = 0;
        start = [
          "launcher"
          # "wallpaper"
          "workspaces"
        ];
        # Clock lives at the end of `end`: a centered clock gets covered when
        # the right lane grows (tray, media title).
        center = [ ];
        end = [
          # system
          "cpu"
          "ram"
          "disk"

          # connectivity
          "network"
          "bluetooth"

          # audio/display
          "volume"
          "brightness"
          "caffeine"

          # status
          "battery"
          "notifications"
          "clipboard"

          # media/tray
          # "media"
          "tray"

          # controls
          "control-center"
          "session"

          "clock"
        ];
      };

      widget = {
        launcher = {
          type = "launcher";
          capsule = false;
        };
        # wallpaper = {
        #   type = "wallpaper";
        #   capsule = false;
        # };
        workspaces = {
          type = "workspaces";
          capsule = false;
        };
        clock = {
          type = "clock";
          capsule = false;
          format = "{:%d %b %H:%M}";
        };
        cpu = {
          type = "sysmon";
          stat = "cpu_usage";
        };
        ram = {
          type = "sysmon";
          stat = "ram_used";
        };
        disk = {
          type = "sysmon";
          stat = "disk_free";
        };
        media = {
          type = "media";
          max_length = 170;
        };
      };

      lockscreen = {
        enabled = true;
        lock_before_suspend = true;
      };

      idle = {
        behavior_order = [
          "lock"
          "screen-off"
          "lock-and-suspend"
        ];
        behavior = {
          screen-off = {
            enabled = true;
            timeout = 150;
            action = "screen_off";
          };
          lock = {
            enabled = true;
            timeout = 1800;
            action = "lock";
          };
          lock-and-suspend = {
            enabled = true;
            timeout = 3600;
            action = "lock_and_suspend";
          };
        };
      };

      wallpaper = {
        enabled = true;
        directory = "${../dotfiles/img}";
        # Declarative wallpaper for every output (no bar widget needed).
        # Picking one in the UI/IPC writes [wallpaper.default] to
        # ~/.local/state/noctalia/settings.toml, which overrides this.
        default.path = "${../dotfiles/img/nixos-bg.png}";
        fill_mode = "crop";
        transition_on_startup = false;
        automation = {
          enabled = false;
          interval_seconds = 1800;
          order = "random";
          pause_on_fullscreen = false;
          recursive = false;
        };
      };
    };
  };

  # Modified keyboard for developers
  # See http://wiki.linuxquestions.org/wiki/List_of_keysyms
  home.file.dev-keyboard = {
    target = ".xkb/symbols/isodev";
    text = ''
      partial default alphanumeric_keys
      xkb_symbols "basic" {

          name[Group1]="ISO keyboard for developers";

          //include "latin(type4)"
          //include "level3(ralt_switch)"
          include "us(altgr-intl)"
          include "level3(caps_switch)"
          modifier_map  Control { <CAPS>, <LCTL> };

          key <AE01> {[           1,           exclam,      exclamdown,          bar   ]};
          key <AE02> {[           2,               at                                  ]};
          key <AE06> {[           6,      asciicircum                                  ]};

          key <AE07> {[           7,        ampersand                                  ]};
          key <AE08> {[           8,         asterisk                                  ]};
          key <AE09> {[           9,        parenleft                                  ]};
          key <AE10> {[           0,       parenright                                  ]};

          key <AD03> {[           e,                E,        EuroSign,     sterling   ]};
          key <AD09> {[           o,                O,       masculine                 ]};

          key <AC01> {[           a,                A,     ordfeminine                 ]};
          key <AC02> {[           s,                S,          ssharp                 ]};

          key <AC10> {[   semicolon,            colon,  dead_diaeresis                 ]};
          key <AC11> {[  apostrophe,         quotedbl,      dead_acute                 ]};

          key <MENU> {[  dead_acute,   dead_diaeresis                                  ]};
          key <LSGT> {[   backslash,              bar                                  ]};
          key <AB06> {[           n,                N,          ntilde,       Ntilde   ]};
          key <AB07> {[           m,                M,              mu,           mu   ]};
          key <AB08> {[       comma,             less                                  ]};
          key <AB09> {[      period,          greater                                  ]};
          key <AB10> {[       slash,         question,    questiondown,    dead_hook   ]};

          key <CAPS>  {  symbols[Group1]=[ Control_L ] };
      };
    '';
  };

  # xdg.configFile."umbriel/config.toml".text = ''
  #   [input.keyboard]
  #   layout = "isodev"
  #
  #   [layout]
  #   mode = "stacking"
  #
  #   [layout.tabs]
  #   default_display = "tabbed"
  #   wrap_focus = true
  #   scroll_switches_tabs = true
  #
  #   [appearance.tab_bar]
  #   style = "titles"
  #   title_format = "{title}"
  #   position = "top"
  #   visible = true
  #   title_align = "center"
  #
  #   [keybinds]
  #   # Keep close to old Sway shortcuts where it makes sense.
  #   "Mod" = "spawn noctalia msg panel-toggle launcher"
  #   "Mod+Return" = "spawn ghostty"
  #   "Mod+Space" = "spawn ghostty -e fish"
  #   "Mod+Shift+Space" = "spawn alacritty"
  #   "Mod+D" = "spawn noctalia msg panel-toggle launcher"
  #   "Mod+Slash" = "cheatsheet-toggle"
  #
  #   # Panel switching
  #   "Mod+A" = "spawn noctalia msg panel-toggle control-center"
  #   "Mod+U" = "spawn noctalia msg panel-toggle clipboard"
  #   "Mod+N" = "spawn noctalia msg panel-toggle notifications"
  #
  #   # Window switching/navigation (Sway-like)
  #   "Mod+Tab" = "window-focus-next"
  #   "Mod+Shift+Tab" = "window-focus-previous"
  #   "Mod+H" = "window-focus-left"
  #   "Mod+J" = "window-focus-down"
  #   "Mod+K" = "window-focus-up"
  #   "Mod+L" = "window-focus-right"
  #   "Mod+Left" = "window-focus-left"
  #   "Mod+Down" = "window-focus-down"
  #   "Mod+Up" = "window-focus-up"
  #   "Mod+Right" = "window-focus-right"
  #
  #   "Mod+Shift+H" = "window-move-left"
  #   "Mod+Shift+J" = "window-move-down"
  #   "Mod+Shift+K" = "window-move-up"
  #   "Mod+Shift+L" = "window-move-right"
  #   "Mod+Shift+Left" = "window-move-left"
  #   "Mod+Shift+Down" = "window-move-down"
  #   "Mod+Shift+Up" = "window-move-up"
  #   "Mod+Shift+Right" = "window-move-right"
  #
  #   # Workspace switching/moving (Sway-like)
  #   "Mod+1" = "workspace-switch --index 1"
  #   "Mod+2" = "workspace-switch --index 2"
  #   "Mod+3" = "workspace-switch --index 3"
  #   "Mod+4" = "workspace-switch --index 4"
  #   "Mod+5" = "workspace-switch --index 5"
  #   "Mod+6" = "workspace-switch --index 6"
  #   "Mod+7" = "workspace-switch --index 7"
  #   "Mod+8" = "workspace-switch --index 8"
  #   "Mod+9" = "workspace-switch --index 9"
  #   "Mod+0" = "workspace-switch --index 10"
  #
  #   "Mod+Shift+1" = "window-move-to-workspace-silent --index 1"
  #   "Mod+Shift+2" = "window-move-to-workspace-silent --index 2"
  #   "Mod+Shift+3" = "window-move-to-workspace-silent --index 3"
  #   "Mod+Shift+4" = "window-move-to-workspace-silent --index 4"
  #   "Mod+Shift+5" = "window-move-to-workspace-silent --index 5"
  #   "Mod+Shift+6" = "window-move-to-workspace-silent --index 6"
  #   "Mod+Shift+7" = "window-move-to-workspace-silent --index 7"
  #   "Mod+Shift+8" = "window-move-to-workspace-silent --index 8"
  #   "Mod+Shift+9" = "window-move-to-workspace-silent --index 9"
  #   "Mod+Shift+0" = "window-move-to-workspace-silent --index 10"
  #
  #   "Mod+Ctrl+Left" = "workspace-previous"
  #   "Mod+Ctrl+Right" = "workspace-next"
  #
  #   # More sway-like tab workflow
  #   "Mod+W" = "column-set-display tabbed"
  #   "Mod+Shift+W" = "column-set-display normal"
  #   "Mod+comma" = "column-focus-tab-previous"
  #   "Mod+period" = "column-focus-tab-next"
  #   "Mod+F" = "workspace-set-layout stacking"
  #   "Mod+Shift+F" = "workspace-set-layout scrolling"
  #   "Mod+Ctrl+F" = "workspace-set-layout master"
  #   "Mod+Ctrl+Shift+F" = "workspace-set-layout dwindle"
  #
  #   "Mod+Shift+S" = "spawn noctalia msg session lock_and_suspend"
  #   "Mod+Shift+B" = "spawn noctalia msg session lock"
  #
  #   "Mod+O" = "spawn zenity --question --text 'Reboot the system\nAre you sure?' && systemctl reboot"
  #   "Mod+Shift+O" = "spawn zenity --question --text 'Poweroff the system\nAre you sure?' && systemctl poweroff"
  #
  #   "Mod+Y" = "workspace-move-to-output-next"
  #   "Mod+I" = "spawn wdisplays"
  #   "Mod+Shift+I" = "spawn noctalia msg settings-open display"
  #   "Mod+S" = "spawn pavucontrol"
  #   "Mod+P" = "spawn pass-menu"
  #   "Mod+Shift+P" = "spawn pass-menu --otp"
  #   "Mod+Shift+M" = "window-toggle-maximize"
  #   "Mod+C" = "spawn noctalia msg screenshot-region"
  #
  #   "XF86AudioRaiseVolume" = "spawn noctalia msg volume-up"
  #   "XF86AudioLowerVolume" = "spawn noctalia msg volume-down"
  #   "XF86AudioMute" = "spawn noctalia msg volume-mute"
  #   "XF86AudioMicMute" = "spawn noctalia msg mic-mute"
  #
  #   "XF86MonBrightnessUp" = "spawn noctalia msg brightness-up"
  #   "XF86MonBrightnessDown" = "spawn noctalia msg brightness-down"
  # '';

  home.packages = with pkgs; [
    pass-menu
    pavucontrol
    wdisplays
  ];

  services.udiskie = {
    # needs `udisks2.enable` = true in NixOS config
    enable = true;
    tray = "auto";
  };

  services.systembus-notify.enable = true;

}
