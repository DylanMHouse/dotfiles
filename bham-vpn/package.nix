{
  lib,
  python3Packages,
  qt6,
  openconnect,
  writeShellScriptBin,
  symlinkJoin,
  server ? "remoteaccess.bham.ac.uk",
}:

let
  f5-saml-login = python3Packages.buildPythonApplication {
    pname = "f5-saml-login";
    version = "0.1.0";
    pyproject = false;

    src = ./f5-saml-login.py;
    dontUnpack = true;

    nativeBuildInputs = [ qt6.wrapQtAppsHook ];
    buildInputs = [ qt6.qtwayland ];
    dependencies = with python3Packages; [
      pyqt6
      pyqt6-webengine
    ];

    # Let the Python wrapper carry the Qt plugin/env setup too.
    dontWrapQtApps = true;
    preFixup = ''
      makeWrapperArgs+=("''${qtWrapperArgs[@]}")
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 $src $out/bin/f5-saml-login
      runHook postInstall
    '';

    meta = {
      description = "SAML login helper that prints an F5 session cookie for openconnect";
      mainProgram = "f5-saml-login";
      platforms = lib.platforms.linux;
    };
  };

  bham-vpn = writeShellScriptBin "bham-vpn" ''
    set -euo pipefail
    server=${lib.escapeShellArg server}

    # Browser login runs as you; only openconnect needs root.
    cookie=$(${lib.getExe f5-saml-login} "$server")

    printf '%s\n' "$cookie" \
      | sudo ${lib.getExe openconnect} --protocol=f5 --cookie-on-stdin "$server" "$@"
  '';
in
symlinkJoin {
  name = "bham-vpn";
  paths = [
    f5-saml-login
    bham-vpn
  ];
  meta.mainProgram = "bham-vpn";
}
