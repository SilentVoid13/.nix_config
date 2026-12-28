{
  description = "Nix system configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "nixpkgs/nixos-26.05";
    nixpkgs-staging.url = "nixpkgs/staging-next";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
    };

    import-tree = {
      url = "github:vic/import-tree";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    arkenfox = {
      url = "github:dwarfmaster/arkenfox-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wayland-pipewire-idle-inhibit = {
      url = "github:rafaelrc7/wayland-pipewire-idle-inhibit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    otter-launcher = {
      url = "github:kuokuo123/otter-launcher/pull/40/head";
      # url = "github:kuokuo123/otter-launcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      # https://github.com/sodiboo/niri-flake/pull/1853
      # url = "github:sodiboo/niri-flake";
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    obsidian-extensions = {
      url = "github:karaolidis/nix-obsidian-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    jiejie-nvim = {
      url = "github:jceb/jiejie.nvim";
      flake = false;
    };

    # nurpkgs = {
    #   url = "github:nix-community/NUR";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    inputs:
    let
      myconf =
        if builtins.pathExists ./extra/conf.nix then
          (import ./extra/conf.nix { })
        else
          (import ./extra/conf.example.nix { });
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      { config, lib, ... }:
      {
        imports = [
          (inputs.import-tree ./modules)
        ];

        # Feature modules can contribute overlays to the shared `pkgs` by setting
        # `nixpkgs.overlays = [ ... ];` at the flake-parts level.
        options.nixpkgs.overlays = lib.mkOption {
          type = lib.types.listOf lib.types.unspecified;
          default = [ ];
          description = "Overlays applied to the perSystem `pkgs` used by all hosts.";
        };

        config = {
          flake.myconf = myconf;
          systems = [
            "x86_64-linux"
            # "aarch64-linux"
            # "x86_64-darwin"
            # "aarch64-darwin"
          ];

          perSystem =
            { system, ... }:
            {
              _module.args.myconf = myconf;
              _module.args.pkgs = import inputs.nixpkgs {
                inherit system;
                config.allowUnfree = true;
                overlays = [
                  (final: prev: {
                    stable = import inputs.nixpkgs-stable {
                      system = prev.system;
                      config.allowUnfree = true;
                    };
                  })
                ]
                ++ config.nixpkgs.overlays;
              };
            };
        };
      }
    );
}
