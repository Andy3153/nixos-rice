## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Lutris config
##

{ config, lib, pkgs, ... }:

# {{{ Variables
let
  cfg      = config.custom.programs.lutris;
  mainUser = config.custom.users.mainUser;
  HM       = config.home-manager.users.${mainUser};

  # {{{ Lutris package
  lutrisPkg = pkgs.lutris.override
  {
    extraLibraries = pkgs: cfg.extraLibraries;
    extraPkgs      = pkgs: cfg.extraPackages;
  };
  # }}}
in
# }}}
{
  # {{{ Options
  options.custom.programs.lutris =
  {
    enable = lib.mkEnableOption "enables Lutris";

    defaultWinePkg = lib.mkOption
    {
      type        = lib.types.nullOr lib.types.package;
      default     = pkgs.proton-ge-bin;
      example     = pkgs.wineWow64Packages.staging;
      description = "Wine/Proton package to set as the default for Lutris. must still be in `winePackages`.";
    };

    extraLibraries = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      description = "extra libraries to include in the Lutris FHSEnv";
    };

    extraPackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      description = "extra packages to include in the Lutris FHSEnv";
    };

    winePackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      default     = [ cfg.defaultWinePkg pkgs.proton-ge-bin ];
      example     = pkgs.wineWow64Packages.staging;
      description = "Wine/Proton packages to be added for Lutris to use";
    };
  };
  # }}}

  config = lib.mkIf cfg.enable
  {
    # {{{ Home-Manager
    home-manager.users.${mainUser} =
    {
      programs.lutris =
      {
        enable             = true;
        defaultWinePackage = cfg.defaultWinePkg;
        package            = lutrisPkg;
        protonPackages     = cfg.winePackages;
        winePackages       = cfg.winePackages;
      };
    };
    # }}}
  };
}
