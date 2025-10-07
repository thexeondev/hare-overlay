{
  description = "Hare compiler binaries.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      tzdata = pkgs.tzdata;
      stdenv = pkgs.stdenv;
      platform = pkgs.lib.toLower stdenv.hostPlatform.uname.system;
      arch = stdenv.hostPlatform.uname.processor;
      qbePlatform =
        {
          x86_64 = "amd64_sysv";
          aarch64 = "arm64";
          riscv64 = "rv64";
        }
        .${arch};
      harec_override = pkgs.harec.overrideAttrs (attrs: {
        version = "0.25.2";
        src = pkgs.fetchFromSourcehut {
          owner = "~sircmpwn";
          repo = "harec";
          rev = "0.25.2";
          hash = "sha256-5+aYoO7khH1wfH0iC6ZiIVZ4Y11+TpIC4yaEEEC00GM=";
        };
        patches = [];
        makeFlags = [
          "PREFIX=${placeholder "out"}"
          "ARCH=${arch}"
          "VERSION=0.25.2"
          "QBEFLAGS=-t${qbePlatform}"
          "CFLAGS=-Iinclude -Wno-error=maybe-uninitialized"
          "CC=${stdenv.cc.targetPrefix}cc"
          "AS=${stdenv.cc.targetPrefix}as"
          "LD=${stdenv.cc.targetPrefix}ld"
        ];
        nativeBuildInputs = [ pkgs.qbe ];
        buildInputs = [ pkgs.qbe ];
      });
    in
    {
      overlays.default = final: prev: {
          harec = harec_override;
          hare = prev.hare.overrideAttrs (attrs: {
            version = "0.25.2";
            src = pkgs.fetchFromSourcehut {
              owner = "~sircmpwn";
              repo = "hare";
              rev = "0.25.2";
              hash = "sha256-aq1LfBQ/BxBEJggP2x6k8bVeBoSKzYxtS4SbMXtw280=";
            };
            patches = [
              # Replace FHS paths with nix store
              (pkgs.replaceVars ./001-tzdata.patch {
                inherit tzdata;
              })
            ];
            nativeBuildInputs = [ pkgs.qbe pkgs.scdoc harec_override ];
          });
      };
    };
}
