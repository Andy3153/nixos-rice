## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Wine config
##

{ config, lib, pkgs, ... }:

let
  cfg = config.custom.programs.wine.wine;
in
{
  # {{{ Options
  options.custom.programs.wine.wine =
  {
    enable        = lib.mkEnableOption "enables Wine";
    extras.enable = lib.mkEnableOption "enables extra programs for Wine";

    package = lib.mkOption
    {
      type        = lib.types.package;
      default     = pkgs.wineWow64Packages.stagingFull;
      description = "Wine package";
    };
  };
  # }}}

  # {{{ Options
  config = lib.mkIf cfg.enable
  {
    custom.extraPackages = lib.lists.flatten
    [
      cfg.package

      (if cfg.extras.enable then with pkgs;
      [
        winetricks
      ] else [])
    ];
  };
  # }}}
}
