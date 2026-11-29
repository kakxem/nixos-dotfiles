{
  config,
  lib,
  pkgs,
  inputs,
  palette,
  palettes,
  ...
}:

with lib;
let
  # Active color palette (semantic keys resolved from theme/palettes.nix)
  p = palettes.${palette};

  workspaceBinds = lib.listToAttrs (
    lib.concatMap (
      index:
      let
        key = toString index;
      in
      [
        {
          name = "Mod+${key}";
          value.action.focus-workspace = index;
        }
        {
          name = "Mod+Shift+${key}";
          value.action.move-column-to-workspace = index;
        }
      ]
    ) (lib.range 1 9)
  );
in
{
  imports = [
    inputs.niri.homeModules.niri
    ../../apps/home/screenshots-wlr.nix
  ];

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    Unit = {
      Description = "Polkit Authentication Agent";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  home.packages = with pkgs; [
    kdePackages."kdeconnect-kde"
    loupe
    kdePackages.qt6ct
    adw-gtk3
    playerctl
  ];

  programs.niri.settings.cursor = {
    theme = "Adwaita";
    size = 16;
  };

  # Enable Num Lock by default (niri input.keyboard.numlock).
  programs.niri.settings.input.keyboard.numlock = mkDefault true;

  # Focus on hover, but do not scroll the workspace to reach the window.
  programs.niri.settings.input.focus-follows-mouse = {
    enable = true;
    max-scroll-amount = "10%";
  };

  # Disable mouse acceleration.
  programs.niri.settings.input.mouse.accel-profile = mkDefault "flat";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 16;
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/nautilus/preferences" = {
        click-policy = "single";
        show-delete-permanently = true;
      };
    };
  };

  programs.niri.settings.spawn-at-startup = [ ];

  programs.niri.settings.binds = {
    "Mod+Space" = {
      hotkey-overlay.title = "Launcher";
      action.spawn = config.desktopShell.commands.launcher;
    };

    "Mod+Return".action.spawn = [ "ghostty" ];
    "Mod+Q".action.close-window = [ ];
    "Mod+O".action.toggle-overview = [ ];

    "Print".action.spawn = [ "screenshot-full" ];

    "Shift+Print".action.spawn = [ "screenshot-region" ];

    "Mod+F".action.maximize-column = [ ];
    "Mod+R".action.set-column-width = "50%";
    "Mod+Shift+F".action.fullscreen-window = [ ];
    "Mod+V".action.toggle-window-floating = [ ];
    "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];

    # OCR: select a screen region and copy the extracted text to the clipboard.
    "XF86Tools".action.spawn = [ "screenshot-ocr" ];

    "Mod+S".action.spawn = config.desktopShell.commands.controlCenter;
    "Mod+Comma".action.spawn = config.desktopShell.commands.settings;

    "Mod+WheelScrollDown" = {
      cooldown-ms = 150;
      action.focus-column-right = [ ];
    };

    "Mod+WheelScrollUp" = {
      cooldown-ms = 150;
      action.focus-column-left = [ ];
    };

    "Mod+Ctrl+WheelScrollDown" = {
      cooldown-ms = 150;
      action.focus-workspace-down = [ ];
    };

    "Mod+Ctrl+WheelScrollUp" = {
      cooldown-ms = 150;
      action.focus-workspace-up = [ ];
    };

    "XF86AudioRaiseVolume" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.volumeUp;
    };
    "XF86AudioLowerVolume" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.volumeDown;
    };
    "XF86AudioMute" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.volumeMute;
    };
    "XF86AudioMicMute" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.micMute;
    };
    "XF86AudioPlay".action.spawn = [
      "playerctl"
      "play-pause"
    ];
    "XF86AudioPause".action.spawn = [
      "playerctl"
      "play-pause"
    ];
    "XF86AudioNext".action.spawn = [
      "playerctl"
      "next"
    ];
    "XF86AudioPrev".action.spawn = [
      "playerctl"
      "previous"
    ];
    "XF86MonBrightnessUp" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.brightnessUp;
    };
    "XF86MonBrightnessDown" = {
      allow-when-locked = true;
      action.spawn = config.desktopShell.commands.brightnessDown;
    };

    "Mod+Escape".action.spawn = config.desktopShell.commands.lock;
    "Mod+Shift+Escape".action.spawn = config.desktopShell.commands.powerMenu;
    "Mod+Shift+E".action.quit = [ ];
  }
  // workspaceBinds;

  programs.niri.settings.outputs = {
    "DP-3" = {
      mode = {
        width = 3840;
        height = 2160;
        refresh = 120.0;
      };
      variable-refresh-rate = false;
    };

    "HDMI-A-1" = {
      mode = {
        width = 3840;
        height = 2160;
        refresh = 120.0;
      };
      variable-refresh-rate = false;
    };
  };

  programs.niri.settings.layout = {
    background-color = p.bg;
    gaps = 4;
    border = {
      enable = true;
      width = 2;
      active.color = p.accent;
      inactive.color = p.comment;
      urgent.color = p.red;
    };
    focus-ring = {
      width = 2;
      active.color = p.accent;
      inactive.color = p.comment;
      urgent.color = p.red;
    };
  };

  programs.niri.settings.window-rules = [
    {
      default-column-width.proportion = 0.5;
      geometry-corner-radius = {
        top-left = 15.0;
        top-right = 15.0;
        bottom-right = 15.0;
        bottom-left = 15.0;
      };
      clip-to-geometry = true;
    }
    {
      matches = [
        {
          app-id = "steam";
          title = "^notificationtoasts_\\d+_desktop$";
        }
      ];
      default-floating-position = {
        x = 0;
        y = 0;
        relative-to = "bottom-right";
      };
      open-focused = false;
    }
  ]
  ++ config.desktopShell.niri.windowRules;

  programs.niri.settings.layer-rules = config.desktopShell.niri.layerRules;

  programs.niri.settings.debug.honor-xdg-activation-with-invalid-serial = [ ];

}
