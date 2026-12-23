## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Specialisation config
##

{ config, lib, ... }:

# {{{ Variables
let
  cfg = config.custom.specialisation;

  enabledSpecialisations = lib.filterAttrs (name: specialisation: specialisation.enable) cfg;
  removeEnableAttr       = name: specialisation: removeAttrs specialisation [ "enable" ];
  specialisationCfg      = lib.mapAttrs removeEnableAttr enabledSpecialisations;
in
# }}}
{
  imports = [ ./specialisations ];

  # {{{ Options
  options.custom.specialisation = lib.mkOption
  {
    type = lib.types.attrsOf (lib.types.submodule ({ name, ... }:
    {
      # {{{ Mirrored nixos specialisation module options
      options =
      {
        enable = lib.mkEnableOption "enables the `${name}` specialisation";

        inheritParentConfig = lib.mkOption
        {
          type        = lib.types.bool;
          default     = true;
          example     = false;
          description = "whether to build on top of the entire system's configuration.";
        };

        configuration = lib.mkOption
        {
          type        = lib.types.deferredModule;
          default     = { };
          description = "NixOS configuration for this specialisation.";
        };
      };
      # }}}

      # {{{ Universal specialisation configuration
      config.configuration =
      {
        system.nixos.tags                     = [ name ];
        environment.etc."specialisation".text = name; # for nh
      };
      # }}}
    }));

    default     = { };
    description = "additional configurations to have available in parallel.";
  };
  # }}}

  config.specialisation = specialisationCfg;
}
