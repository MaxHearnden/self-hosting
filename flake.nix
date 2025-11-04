{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, self }:
  let inherit (nixpkgs) legacyPackages lib;
  in {
    packages = lib.mapAttrs (system: pkgs: {
      default = pkgs.dockerTools.buildImage {
        name = "compsoc-container";
        tag = "0.2.0";
        copyToRoot = [
          pkgs.busybox
          pkgs.bashInteractive
          pkgs.coreutils-full
          pkgs.gnutar
          pkgs.gzip
          pkgs.gnugrep
          pkgs.which
          pkgs.curl
          pkgs.less
          pkgs.wget
          pkgs.man
          pkgs.cacert.out
          pkgs.findutils
          pkgs.dig
          pkgs.p11-kit.bin
          pkgs.neovim
          pkgs.emacs
          pkgs.nano

          pkgs.nss.tools

          pkgs.knot-dns
          pkgs.caddy

          (
            builtins.path {
              path = ./.;
              name = "etc";
              filter = pkgs.nix-gitignore.gitignoreFilterPure (_: _: true) [
                "!/etc"
              ] ./.;
            })
        ];
        config = {
          Entrypoint = [ "/linuxrc" ];
          Env = [ "PATH=/bin" ];
        };
      };
    }) legacyPackages;
  };
}
