#
#  General Home-manager configuration
#

{
  user,
  desktop,
  desktopShell,
  ...
}:

let
  desktopHomeModules = {
    gnome = [ ../modules/desktops/gnome/home.nix ];
    hyprland = [ ../modules/desktops/hyprland/home.nix ];
    kde = [ ../modules/desktops/kde/home.nix ];
    niri = [ ../modules/desktops/niri/home.nix ];
    umbriel = [ ../modules/desktops/umbriel/home.nix ];
  };

  desktopShellHomeModules = {
    dux = [ ../modules/apps/home/desktop-shells/dux.nix ];
    noctalia = [ ../modules/apps/home/desktop-shells/noctalia.nix ];
  };

  shellDesktops = [
    "hyprland"
    "niri"
    "umbriel"
  ];
in
{
  imports = [
    ../modules/apps/home
    ../modules/config/theming/home.nix
  ]
  ++ (if builtins.elem desktop shellDesktops then desktopShellHomeModules.${desktopShell} else [ ])
  ++ (desktopHomeModules.${desktop} or [ ]);

  home = {
    username = "${user}";
    homeDirectory = "/home/${user}";
    stateVersion = "24.05";
  };

  fonts.fontconfig.enable = true;

  programs = {
    home-manager.enable = true;
  };

}
