## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Steam config
##

{ config, lib, pkgs, ... }:

let
  cfg     = config.custom.programs.steam;
  cfgWine = config.custom.programs.wine;
in
{
  options.custom.programs.steam =
  {
    enable                  = lib.mkEnableOption "enables Steam";
    gamescopeSession.enable = lib.mkEnableOption "enables Steam GameScope session";

    extraCompatPackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      default     = [ cfgWine.proton.package ];
      description = "extra packages to add as compatiblity tools";
    };

    extraPackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      default     = [ ];
      description = "extra packages to add to the Steam FHSEnv (also used by steam-run)";
    };
  };

  config = lib.mkIf cfg.enable
  {
    custom.extraPackages = with pkgs;
    [
      depotdownloader # for-steam
    ];

    programs.steam =
    {
      enable                       = true;
      dedicatedServer.openFirewall = true;
      extest.enable                = true; # for-steam for-controllers
      extraCompatPackages          = cfg.extraCompatPackages;
      extraPackages                = cfg.extraPackages;
      gamescopeSession.enable      = cfg.gamescopeSession.enable;
      protontricks.enable          = true; # for-steam for-wine
      remotePlay.openFirewall      = true;
    };

    custom =
    {
      programs.java.enable = true;

      # {{{ Unfree package whitelist
      nix.unfreeWhitelist =
      [
        "steam"
        "steam-original"
        "steam-run"
        "steam-unwrapped"
      ];
      # }}}
    };
  };
}
