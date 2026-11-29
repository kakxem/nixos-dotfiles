{ lib, ... }:

let
  rules = lib.types.listOf lib.types.attrs;
in
{
  options.desktopShell = {
    commands = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      readOnly = true;
      description = "Commands exposed by the selected desktop shell.";
    };

    niri = {
      windowRules = lib.mkOption {
        type = rules;
        default = [ ];
        description = "Niri window rules required by the selected desktop shell.";
      };

      layerRules = lib.mkOption {
        type = rules;
        default = [ ];
        description = "Niri layer rules required by the selected desktop shell.";
      };
    };

    umbriel.extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Umbriel rules required by the selected desktop shell.";
    };
  };
}
