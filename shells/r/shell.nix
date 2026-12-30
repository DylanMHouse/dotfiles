{
  pkgs ? import <nixpkgs> { },
}:

let
  rLibs = with pkgs.rPackages; [
    tidyverse
    rmarkdown
    knitr
    data_table
    devtools
    futurize
    DESeq2
    Seurat
    bambu
  ];

  myRstudio = pkgs.rstudioWrapper.override { packages = rLibs; };
  myR = pkgs.rWrapper.override { packages = rLibs; };
in
pkgs.mkShell {
  packages = [
    myR
    myRstudio
  ];

  shellHook = ''
    export R_LIBS_USER="''${XDG_DATA_HOME:-$HOME/.local/share}/R"
  '';
}
