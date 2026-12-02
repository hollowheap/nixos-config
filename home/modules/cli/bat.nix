{ config, pkgs, ... }:
{
  home.sessionVariables = {
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    MANROFFOPT = "-c";
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "wallust";
    };
    extraPackages = with pkgs.bat-extras; [
      batman
      batgrep
      batpipe
      batwatch
    ];
  };

  programs.wallust.settings = {
    templates.bat = {
      template = "bat.tmTheme";
      target = "${config.xdg.configHome}/bat/themes/wallust.tmTheme";
    };
    hooks.bat = "${pkgs.bat}/bin/bat cache --build 2>/dev/null || true";
  };
}
