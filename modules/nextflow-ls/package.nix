{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  jdk21_headless,
}:

stdenvNoCC.mkDerivation rec {
  pname = "nextflow-language-server";
  version = "26.10.2";

  src = fetchurl {
    url = "https://github.com/nextflow-io/language-server/releases/download/v${version}/language-server-all.jar";
    hash = "sha256-IDJneGUcXF5fQKVwwiddH1IEGZQWJDhqKxoRHx36SyY=";
  };

  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/share/nextflow-ls/language-server-all.jar
    makeWrapper ${jdk21_headless}/bin/java $out/bin/nextflow-language-server \
      --add-flags "-jar $out/share/nextflow-ls/language-server-all.jar"
    runHook postInstall
  '';

  meta = {
    description = "Language server for Nextflow";
    homepage = "https://github.com/nextflow-io/language-server";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    mainProgram = "nextflow-language-server";
  };
}
