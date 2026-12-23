## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## GPU passthrough specialisation config
##

{ config, lib, ... }:

let
  hwInfo = config.custom.hardware.info;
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
          cpu    = hwInfo.cpu.manufacturer;
          gpu    = hwInfo.dgpu.manufacturer;
          gpuIDs = hwInfo.dgpu.pciBusIds;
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
