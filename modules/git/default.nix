{ lib, pkgs, ... }:

{
  packages = [ pkgs.git ];

  xdg.config.files."git/config" = {
    generator = lib.generators.toGitINI;
    value = {
      user = {
        email = "d.housexyz@proton.me";
        name = "Dylan House";
      };
    };
  };
}
