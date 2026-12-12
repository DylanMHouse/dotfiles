{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zlib,
}:

stdenv.mkDerivation rec {
  pname = "mlux";
  version = "2.4.0";

  src = fetchurl {
    url = "https://github.com/saka1/mlux/releases/download/v${version}/mlux-v${version}-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-kGyhWu6kS54vZpKCuZOlhH89vj1+NS/HP/xaCCNJ4kg=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [
    zlib
    stdenv.cc.cc.lib # libgcc_s
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 mlux $out/bin/mlux
    install -Dm644 -t $out/share/licenses/mlux LICENSE OFL-*.txt
    runHook postInstall
  '';

  meta = {
    description = "Markdown viewer that renders through Typst into Kitty-graphics terminals";
    homepage = "https://github.com/saka1/mlux";
    license = with lib.licenses; [
      mit
      ofl
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "mlux";
    platforms = [ "x86_64-linux" ];
  };
}
