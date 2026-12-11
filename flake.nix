## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## NixOS flake by Andy3153
## created   02/12/23 ~ 15:17:52
## rewrote   15/03/24 ~ 16:56:09
##

{
  description = "Andy3153's NixOS flake";

  # {{{ Inputs
  inputs =
  {
    # {{{ NixPkgs
    nixpkgs.url                = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs_unstable.url       = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs_unstable-small.url = "github:nixos/nixpkgs/nixos-unstable-small";
    nixpkgs_stable.url         = "github:nixos/nixpkgs/nixos-26.11";
    # }}}

    # {{{ NixOS Hardware
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    # }}}

    # {{{ Lanzaboote
    lanzaboote =
    {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote_unstable =
    {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    lanzaboote_stable =
    {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ Nix Index Database
    nix-index-database =
    {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database_unstable =
    {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    nix-index-database_stable =
    {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ Determinate Systems' Nix
    detsys-nix =
    {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    detsys-nix_unstable =
    {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    detsys-nix_stable =
    {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ Nix-Flatpak
    nix-flatpak.url = "github:gmodena/nix-flatpak/latest";
    # }}}

    # {{{ Home-Manager
    home-manager =
    {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager_unstable =
    {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    home-manager_stable =
    {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ NixOS-VFIO
    nixos-vfio =
    {
      url = "github:j-brn/nixos-vfio";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-vfio_unstable =
    {
      url = "github:j-brn/nixos-vfio";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    nixos-vfio_stable =
    {
      url = "github:j-brn/nixos-vfio";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ Disko
    disko =
    {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko_unstable =
    {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs_unstable";
    };

    disko_stable =
    {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs_stable";
    };
    # }}}

    # {{{ Spicetify
    spicetify.url = "github:Gerg-L/spicetify-nix";
    # }}}
  };
  # }}}

  # {{{ Outputs
  outputs = inputs@
  # {{{ Inputs
  {
    self,

    nixpkgs_unstable,
    nixpkgs_unstable-small,
    nixpkgs_stable,
    nixpkgs,

    nixos-hardware,

    lanzaboote_unstable,
    lanzaboote_stable,
    lanzaboote,

    nix-index-database_unstable,
    nix-index-database_stable,
    nix-index-database,

    detsys-nix_stable,
    detsys-nix_unstable,
    detsys-nix,

    nix-flatpak,

    home-manager_unstable,
    home-manager_stable,
    home-manager,

    nixos-vfio_unstable,
    nixos-vfio_stable,
    nixos-vfio,

    disko_unstable,
    disko_stable,
    disko,

    spicetify,

    ...
  }:
  # }}}
  # {{{ Variables
  let
    # {{{ Supported architectures
    supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
    forEachSystem = f: nixpkgs.lib.genAttrs supportedSystems (system: f
    {
      pkgs    = import nixpkgs { inherit system; };
      my-pkgs = self.outputs.packages.${system};
    });
    # }}}

    # {{{ `lib.hm` in `lib`
    lib = nixpkgs.lib.extend (_: _: { inherit (home-manager.lib) hm; });
    # }}}
  in
  # }}}
  {
    # {{{ NixOS configurations
    nixosConfigurations =
    {
      # {{{ sparkle | ASUS TUF F15 FX506HM
      sparkle = lib.nixosSystem
      {
        specialArgs = { inherit inputs; }; # access inputs in config
        modules =
        [
          { networking.hostName = "sparkle"; } # Hostname

          # {{{ Add flake inputs to configuration
          (
            { config, ... }:
            {
              _module.args =
              {
                pkgs-unstable       = import nixpkgs_unstable       { config = config.nixpkgs.config; };
                pkgs-unstable-small = import nixpkgs_unstable-small { config = config.nixpkgs.config; };
                pkgs-stable         = import nixpkgs_stable         { config = config.nixpkgs.config; };
                my-pkgs             = self.outputs.packages.x86_64-linux;
              };
            }
          )
          # }}}

          nixos-hardware.nixosModules.asus-fx506hm
          lanzaboote.nixosModules.lanzaboote
          nix-index-database.nixosModules.default
          detsys-nix.nixosModules.default
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          (import "${nixos-vfio}/modules/kvmfr" { std = nixos-vfio.inputs.nix-std.lib; })
          (import "${nixos-vfio}/modules/vfio")
          disko.nixosModules.disko
          spicetify.nixosModules.spicetify

          ./hosts/sparkle
        ];
      };
      # }}}

      # {{{ fidget | Lenovo ThinkPad X280
      fidget = lib.nixosSystem
      {
        specialArgs = { inherit inputs; }; # access inputs in config
        modules =
        [
          { networking.hostName = "fidget"; } # Hostname

          # {{{ Add flake inputs to configuration
          (
            { config, ... }:
            {
              _module.args =
              {
                pkgs-unstable       = import nixpkgs_unstable       { config = config.nixpkgs.config; };
                pkgs-unstable-small = import nixpkgs_unstable-small { config = config.nixpkgs.config; };
                pkgs-stable         = import nixpkgs_stable         { config = config.nixpkgs.config; };
                my-pkgs             = self.outputs.packages.x86_64-linux;
              };
            }
          )
          # }}}

          # {{{ Dummy modules so I don't have to import inputs I don't need
          ({ options, lib, ... }:
          {
            options =
            {
              virtualisation.kvmfr = lib.mkOption { };
              virtualisation.vfio  = lib.mkOption { };
            };
          })
          # }}}

          nixos-hardware.nixosModules.lenovo-thinkpad-x280
          lanzaboote.nixosModules.lanzaboote
          nix-index-database.nixosModules.default
          detsys-nix.nixosModules.default
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          disko.nixosModules.disko
          spicetify.nixosModules.spicetify

          ./hosts/fidget
        ];
      };
      # }}}

      # {{{ helix | Lenovo Ideapad 320
      helix = lib.nixosSystem
      {
        specialArgs = { inherit inputs; }; # access inputs in config
        modules =
        [
          { networking.hostName = "helix"; } # Hostname

          # {{{ Add flake inputs to configuration
          (
            { config, ... }:
            {
              _module.args =
              {
                pkgs-unstable       = import nixpkgs_unstable       { config = config.nixpkgs.config; };
                pkgs-unstable-small = import nixpkgs_unstable-small { config = config.nixpkgs.config; };
                pkgs-stable         = import nixpkgs_stable         { config = config.nixpkgs.config; };
                my-pkgs             = self.outputs.packages.x86_64-linux;
              };
            }
          )
          # }}}

          # {{{ Dummy modules so I don't have to import inputs I don't need
          ({ options, lib, ... }:
          {
            options =
            {
              programs.spicetify         = lib.mkOption { };
              services.flatpak.overrides = lib.mkOption { };
              services.flatpak.packages  = lib.mkOption { };
              services.flatpak.update    = lib.mkOption { };
              virtualisation.kvmfr       = lib.mkOption { };
              virtualisation.vfio        = lib.mkOption { };
            };
          })
          # }}}

          lanzaboote.nixosModules.lanzaboote
          nix-index-database.nixosModules.default
          detsys-nix_unstable.nixosModules.default
          home-manager.nixosModules.home-manager
          disko.nixosModules.disko

          ./hosts/helix
        ];
      };
      # }}}
    };
    # }}}

    # {{{ NixOS modules
    nixosModules = rec
    {
      default    = nixos-rice;
      nixos-rice = ./modules;
    };
    # }}}

    # {{{ Packages
    packages = forEachSystem ({ pkgs, my-pkgs }:
    {
      batnotifsd               = pkgs.callPackage ./pkgs/batnotifsd.nix               { };
      plymouth-spinnerv2-theme = pkgs.callPackage ./pkgs/plymouth-spinnerv2-theme.nix { };
      weather4bar              = pkgs.callPackage ./pkgs/weather4bar.nix              { };
    });
    # }}}

    # {{{ Templates
    templates = rec
    {
      default = devenv-empty;

      # {{{ Development environments
      # {{{ Empty
      devenv-empty =
      {
        path = ./templates/devenv/empty;
        description = "Empty development environment";
      };
      # }}}

      # {{{ Python
      devenv-python =
      {
        path = ./templates/devenv/python;
        description = "Python development environment";
      };
      devenv-py = devenv-python;
      # }}}
      # }}}
    };
    # }}}
  };
  # }}}
}
