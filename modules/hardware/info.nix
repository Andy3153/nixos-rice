## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Hardware information config
##

{ lib, ... }:

{
  options.custom.hardware.info =
  {
    mainBatteryId = lib.mkOption
    {
      type        = lib.types.nullOr lib.types.str;
      default     = null;
      example     = "BAT0";
      description = "the battery ID of the main battery of the device. usually applicable to laptops. see `/sys/class/power_supply/BAT*` for your battery ID.";
    };
  };
}

