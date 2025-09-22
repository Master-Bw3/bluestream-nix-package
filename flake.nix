{
  description = "Bluestream";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    (flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in
      {
        packages = with pkgs; rec {
          bluestream =
            let
              run-script = ''
                #!/usr/bin/env bash
                pushd $out/bin
                ${pkgs.deno}/bin/deno run --no-lock --env-file=\''${BLUESTREAM_ENV} --allow-env=DENO_DEPLOYMENT_ID,BLUESKY_IDENTIFIER,BLUESKY_PASSWORD --allow-read=index.html,.env --allow-net=0.0.0.0,bsky.social --watch server.ts
                popd
              '';
            in
            stdenv.mkDerivation {

              pname = "bluestream";
              version = "v1.0";

              src = fetchTarball {
                url = "https://github.com/kawarimidoll/bluestream/archive/576db08ae2d2da50225e24ec27442ef67da10fc2.tar.gz";
                sha256 = "1dsjfkhkbrw357yif7n612c3q6350hkk0iqj7ym549kwrvvb75mi";
              };

              buildInputs = [
              ];

              buildPhase = ''

              '';

              installPhase = ''
                mkdir -p $out/bin
                cp -r . $out/bin
                touch $out/bin/bluestream
                chmod +x $out/bin/bluestream
                echo "${run-script}" > $out/bin/bluestream
              '';
            };
          default = bluestream;
        };

        devshells.default = pkgs.mkShell {
          buildInputs = with pkgs; [

          ];
        };
      }
    ))
    // {
      nixosModules.bluestream = (import ./module.nix) self.packages;
    };
}
