{ lib, ... }:

let
  inherit (lib) mkOption;
  inherit (lib.types) bool str unspecified;

  color = import ../../../lib/color.nix { inherit lib; };
  inherit (color) detectContrast;
in
{
  options.styles.pills = {
    enable = mkOption {
      type = bool;
      default = true;
      description = "Enable centralized pill style tokens.";
    };

    symbols = {
      left = mkOption {
        type = str;
        default = "";
        description = "Left pill cap glyph (U+E0B6).";
      };

      right = mkOption {
        type = str;
        default = "";
        description = "Right pill cap glyph (U+E0B4).";
      };

      separator = mkOption {
        type = str;
        default = " │ ";
        description = "Separator between grouped items inside a single pill.";
      };
    };

    charcoal = mkOption {
      type = str;
      default = "#2e2e2e";
      description = "Surface background color for pill content body.";
    };

    charcoalFg = mkOption {
      type = str;
      default = "#ffffff";
      description = "Foreground text color for pill content body.";
    };

    detectContrast = mkOption {
      type = unspecified;
      default = detectContrast;
      description = "Contrast detection function: returns black for bright backgrounds, white for dark.";
    };
  };
}
