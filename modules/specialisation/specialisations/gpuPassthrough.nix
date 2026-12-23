## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## GPU passthrough specialisation config
##

{ config, lib, ... }:

let
  cfgNvidia = config.custom.hardware.nvidia;
in
{
  config.custom.specialisation.gpuPassthrough.configuration =
  {
    custom =
    {
      hardware =
      {
        gpuPassthrough =
        {
          enable = true;
          cpu    = "intel";
          gpu    = "nvidia";
          gpuIDs = [ "10de:2520" "10de:228e" ]; # 3060 mobile
        };

        nvidia =
        {
          enable       = lib.mkForce false;
          prime.enable = lib.mkForce false;
        };
      };
    };
  };
}
