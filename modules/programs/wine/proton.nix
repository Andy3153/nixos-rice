## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Proton config
##

{ config, lib, pkgs, ... }:

let
  cfg = config.custom.programs.wine.proton;
in
{
  # {{{ Options
  options.custom.programs.wine.proton =
  {
    extras.enable = lib.mkEnableOption "enables extra programs for Proton";

    package = lib.mkOption
    {
      type        = lib.types.package;
      default     = pkgs.proton-ge-bin;
      description = "Proton package";
    };
  };
  # }}}

  # {{{ Options
  config =
  {
    custom.extraPackages = lib.mkIf cfg.extras.enable (with pkgs;
    [
      protontricks
    ]);
  };
  # }}}
}
