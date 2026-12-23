## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Hardware information config
##

{ lib, ... }:

{
  options.custom.hardware.info =
  {
    # {{{ CPU
    cpu =
    {
      manufacturer = lib.mkOption
      {
        type        = lib.types.nullOr (lib.types.enum [ "intel" "amd" ]);
        default     = null;
        example     = "intel";
        description = "the manufacturer of the CPU of the machine.";
      };
    };
    # }}}

    # {{{ dGPU
    dgpu =
    {
      manufacturer = lib.mkOption
      {
        type        = lib.types.nullOr (lib.types.enum [ "nvidia" ]);
        default     = null;
        example     = "nvidia";
        description = "the manufacturer of the dedicated GPU of the machine.";
      };

      pciBusIds = lib.mkOption
      {
        type        = lib.types.nullOr (lib.types.listOf lib.types.str);
        default     = null;
        example     = [ "10de:2520" "10de:228e" ]; # 3060 mobile
        description = "the PCI bus IDs of the GPU components (GPU itself and audio board).";
      };
    };
    # }}}

    # {{{ Main battery ID
    mainBatteryId = lib.mkOption
    {
      type        = lib.types.nullOr lib.types.str;
      default     = null;
      example     = "BAT0";
      description = "the battery ID of the main battery of the device. usually applicable to laptops. see `/sys/class/power_supply/BAT*` for your battery ID.";
    };
    # }}}
  };
}

