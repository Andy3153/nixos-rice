## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## No firewall specialisation config
##

{ lib, ... }:

{
  config.custom.specialisation.noFirewall.configuration =
  {
    networking.firewall.enable = lib.mkForce false;
  };
}
