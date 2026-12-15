{
  description = "Common Lisp toolkit for safer, more ergonomic CFFI foreign-function usage";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    cl-nix-forge = {
      url = "github:nerima-lisp/cl-nix-forge/v0.8.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.orgsite.follows = "orgsite";
    };

    orgsite = {
      url = "github:nerima-lisp/orgsite/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cl-weave = {
      url = "github:nerima-lisp/cl-weave/v1.7.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      cl-nix-forge,
      orgsite,
      cl-weave,
      treefmt-nix,
      ...
    }:
    let
      # aarch64-darwin included alongside the CI-gated x86_64-linux so
      # `nix build`/`nix flake check` work on the aarch64-darwin dev machine
      # too -- this reverts PACKAGE_STANDARD.org's 2026-08-01 Linux-only
      # decision the same way every other current sibling repo already has
      # (cl-codec-kit, cl-nyancat, cl-prolog, cl-dataflow).
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    cl-nix-forge.lib.${nixpkgs.lib.head systems}.mkPackageFlake {
      inherit self systems nixpkgs;

      pname = "cl-cffi-kit";
      asd = ./cl-cffi-kit.asd;
      root = ./.;

      meta = {
        description = "Common Lisp toolkit for safer, more ergonomic CFFI foreign-function usage";
        homepage = "https://github.com/nerima-lisp/cl-cffi-kit";
        license = nixpkgs.lib.licenses.mit;
      };

      lispDependencies = ctx: [
        (cl-nix-forge.lib.${ctx.system}.fromNixpkgsLisp {
          drv = nixpkgs.legacyPackages.${ctx.system}.sbclPackages.cffi;
          lispImplementation = "sbcl";
        })
      ];

      lispCheckDependencies = ctx: [ cl-weave.packages.${ctx.system}.cl-weave ];

      # orgsite validates links and navigation in the checks.docs gate.
      docs.root = ./docs;
      docs.orgsite = orgsite;

      treefmt.evalModule = treefmt-nix.lib.evalModule;
    };
}
