## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Root user config
##

{ config, lib, pkgs, ... }:

let
  cfg    = config.custom.users.root;
  cfgZsh = config.custom.programs.zsh;
in
{
  options.custom.users.root.enable = lib.mkOption
  {
    type        = lib.types.bool;
    default     = true;
    example     = false;
    description = "enables root user";
  };

  config = lib.mkIf cfg.enable
  {
    users =
    {
      users.root =
      {
        initialPassword = "sdfsdf";
        shell           = lib.mkIf cfgZsh.root.enable pkgs.zsh;
      };
    };
  };
}
