{ pkgs, ... }:

{
  programs.prismlauncher = {
    enable = true;
    package = pkgs.prismlauncher.override {
      jdks = [ pkgs.jdk21 ];
    };
    settings = {
      MinMemAlloc = 2048;
      MaxMemAlloc = 8192;
      EnableFeralGamemode = true;
      EnableMangoHud = true;
    };
  };

  programs.mangohud.enable = true;
}
