{ lib, ... }:

let
  desktopFiles = {
    "autostart/brave-origin.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Brave Origin
      Exec=brave-origin %U
      Terminal=false
      Categories=Network;WebBrowser;
    '';

    "autostart/org.telegram.desktop.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Telegram
      Exec=Telegram -- %U
      Terminal=false
      Categories=Chat;Network;InstantMessaging;Qt;
    '';

    "autostart/proton.vpn.app.gtk.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Proton VPN
      Exec=protonvpn-app
      Terminal=false
      Categories=Network;
    '';

    "autostart/discord.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Discord
      Exec=discord
      Terminal=false
      Categories=Network;InstantMessaging;Chat;
    '';
  };

  desktopId = file: lib.removeSuffix ".desktop" (lib.removePrefix "autostart/" file);
in
{
  options.autostart.apps = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    readOnly = true;
    description = "Desktop ids of the apps this module starts.";
  };

  config = {
    xdg.configFile = desktopFiles;
    autostart.apps = map desktopId (lib.attrNames desktopFiles);
  };
}
