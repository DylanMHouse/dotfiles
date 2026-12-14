{
  description = "nf-core development shell (Nextflow + nf-core/tools)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});

      nfCoreSpec = "nf-core";
    in {
      devShells = forAll (pkgs:
        let python = pkgs.python312;
        in {
          default = pkgs.mkShell {
            packages = [
              pkgs.nextflow
              pkgs.jdk21_headless
              python
              pkgs.uv
              pkgs.git
              pkgs.pre-commit
              pkgs.prettier
            ];

            LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
              pkgs.stdenv.cc.cc.lib
              pkgs.zlib
            ];

            UV_PYTHON_DOWNLOADS = "never";
            NFCORE_NO_VERSION_CHECK = "1";

            shellHook = ''
              if [ ! -d .venv ]; then
                uv venv --quiet --python ${python}/bin/python .venv
              fi
              source .venv/bin/activate

              if ! command -v nf-core >/dev/null 2>&1; then
                echo "Installing ${nfCoreSpec} into .venv ..."
                uv pip install --quiet "${nfCoreSpec}"
              fi

              echo "nextflow $(nextflow -v 2>/dev/null | awk '{print $3}') | $(nf-core --version 2>/dev/null)"
            '';
          };
        });
    };
}
