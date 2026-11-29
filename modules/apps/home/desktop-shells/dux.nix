{
  config,
  desktop,
  lib,
  pkgs,
  inputs,
  palette,
  palettes,
  ...
}:

let
  p = palettes.${palette};

  luma =
    color:
    let
      c = lib.toLower color;
      channel = offset: lib.fromHexString (builtins.substring offset 2 c);
    in
    299 * channel 1 + 587 * channel 3 + 114 * channel 5;

  onColor = color: if luma color > 128000 then p.black else p.white;

  themePath = "${config.xdg.configHome}/dms/themes/kakxem/theme.json";

  theme = {
    dark = {
      name = "Kakxem ${p.name}";
      primary = p.accent;
      primaryText = onColor p.accent;
      primaryContainer = p.bg2;
      secondary = p.accent2;
      surface = p.bg;
      surfaceText = p.fg;
      surfaceVariant = p.bg1;
      surfaceVariantText = p.fg_idle;
      surfaceTint = p.accent;
      background = p.bg;
      backgroundText = p.fg;
      outline = p.comment;
      surfaceContainerLowest = p.bg2;
      surfaceContainerLow = p.bg1;
      surfaceContainer = p.bg1;
      surfaceContainerHigh = p.bg2;
      surfaceContainerHighest = p.bg2;
    };
  };
in
{
  imports = [
    inputs.dux.homeModules.dank-material-shell
  ]
  ++ lib.optional (desktop == "niri") inputs.dux.homeModules.niri;

  desktopShell.commands = {
    launcher = [
      "dms"
      "ipc"
      "call"
      "spotlight"
      "toggle"
    ];
    controlCenter = [
      "dms"
      "ipc"
      "call"
      "control-center"
      "toggle"
    ];
    settings = [
      "dms"
      "ipc"
      "call"
      "settings"
      "toggle"
    ];
    volumeUp = [
      "dms"
      "ipc"
      "call"
      "audio"
      "increment"
      "3"
    ];
    volumeDown = [
      "dms"
      "ipc"
      "call"
      "audio"
      "decrement"
      "3"
    ];
    volumeMute = [
      "dms"
      "ipc"
      "call"
      "audio"
      "mute"
    ];
    micMute = [
      "dms"
      "ipc"
      "call"
      "audio"
      "micmute"
    ];
    lock = [
      "dms"
      "ipc"
      "call"
      "lock"
      "lock"
    ];
    powerMenu = [
      "dms"
      "ipc"
      "call"
      "powermenu"
      "toggle"
    ];
    brightnessUp = [
      "dms"
      "ipc"
      "call"
      "brightness"
      "increment"
      "5"
      ""
    ];
    brightnessDown = [
      "dms"
      "ipc"
      "call"
      "brightness"
      "decrement"
      "5"
      ""
    ];
  };

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;

    # matugen would rewrite the GTK, Qt and terminal files the theming module owns.
    enableDynamicTheming = false;

    settings = {
      currentThemeName = "custom";
      currentThemeCategory = "custom";
      customThemeFile = themePath;
      generateThemeAtStartup = false;
    };
  }
  // lib.optionalAttrs (desktop == "niri") {
    # Dux's niri module would otherwise write its own binds and compositor config.
    niri.enableKeybinds = false;
    niri.includes.enable = false;
  };

  # dms reads theme.json only at startup, so the hash restarts it on a palette change.
  systemd.user.services.dms.Service.Environment = lib.mkAfter [
    "DMS_THEME_HASH=${builtins.hashString "sha256" (builtins.toJSON theme)}"
  ];

  # The autostart apps start in parallel with dms, which has to be up first.
  xdg.configFile =
    lib.listToAttrs (
      map (
        id:
        lib.nameValuePair "systemd/user/app-${id}@autostart.service.d/10-dux-shell.conf" {
          text = ''
            [Unit]
            Wants=dms.service
            After=dms.service
          '';
        }
      ) config.autostart.apps
    )
    // {
      "dms/themes/kakxem/theme.json".source = (pkgs.formats.json { }).generate "dms-theme.json" theme;
    };
}
