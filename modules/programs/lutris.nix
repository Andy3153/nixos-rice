## vim: set fenc=utf-8 ts=2 sw=0 sts=0 sr et si tw=0 fdm=marker fmr={{{,}}}:
##
## Lutris config
##

{ config, lib, pkgs, ... }:

# {{{ Variables
let
  cfg       = config.custom.programs.lutris;
  cfgNvidia = config.custom.hardware.nvidia;
  cfgWine   = config.custom.programs.wine;
  mainUser  = config.custom.users.mainUser;

  defaultApps         = config.custom.xdg.mime.defaultApplications;
  defaultTerminalName = lib.strings.removeSuffix ".desktop" defaultApps.terminal;

  HM = config.home-manager.users.${mainUser};

  configHome = HM.xdg.configHome;
  gamesDir = config.custom.xdg.userDirs.extraConfig.GAMES;

  # {{{ Overwrite file with exceptions
  # {{{ Script
  overwriteExceptScript = pkgs.writeText "overwriteExcept.awk"
  ''
    FILENAME == ARGV[1] { pat[++n] = $0; next }
    {
      hit = 0
      for (i = 1; i <= n && !hit; i++) if ($0 ~ pat[i]) hit = i
    }
    FILENAME == ARGV[2] { if (hit) saved[hit, ++have[hit]] = $0; next }
    hit { k = ++used[hit]; if ((hit, k) in saved) $0 = saved[hit, k] }
    { print }
    END {
      for (i = 1; i <= n; i++)
        if (have[i] > used[i]) print "warning: no placeholder for " pat[i] > "/dev/stderr"
    }
  '';
  # }}}

  # {{{ Function
  overwriteExcept = { target, source, keep }:
    lib.hm.dag.entryAfter [ "linkGeneration" ]
    ''
      run ${pkgs.writeShellScript "overwriteExcept"
      ''
        set -eu
        target=${lib.escapeShellArg target}
        old=$target
        [ -e "$old" ] || old=/dev/null
        mkdir -p "$(dirname "$target")"
        ${lib.getExe pkgs.gawk} -f ${overwriteExceptScript} \
          ${pkgs.writeText "patterns" (lib.concatMapStrings (p: p + "\n") keep)} \
          "$old" ${source} > "$target.tmp"
        mv "$target.tmp" "$target"
      ''}
    '';
  # }}}
  # }}}

  # {{{ Lutris package
  lutrisPkg = pkgs.lutris.override
  {
    extraLibraries = pkgs: cfg.extraLibraries;
    extraPkgs      = pkgs: cfg.extraPackages;
  };
  # }}}
in
# }}}
{
  # {{{ Options
  options.custom.programs.lutris =
  {
    enable = lib.mkEnableOption "enables Lutris";

    defaultWinePackage = lib.mkOption
    {
      type        = lib.types.nullOr lib.types.package;
      default     = pkgs.proton-ge-bin;
      example     = pkgs.wineWow64Packages.staging;
      description = "Wine/Proton package to set as the default for Lutris. must still be in `winePackages`/`protonPackages`.";
    };

    extraLibraries = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      description = "extra libraries to include in the Lutris FHSEnv";
    };

    extraPackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      description = "extra packages to include in the Lutris FHSEnv";
    };

    protonPackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      default     = [ cfgWine.proton.package ];
      description = "Proton packages to be added for Lutris to use";
    };

    winePackages = lib.mkOption
    {
      type        = lib.types.listOf lib.types.package;
      default     = [ cfgWine.wine.package ];
      description = "Wine packages to be added for Lutris to use";
    };
  };
  # }}}

  # {{{ Config
  config = lib.mkIf cfg.enable
  {
    # {{{ Home-Manager
    home-manager.users.${mainUser} =
    {
      # {{{ Lutris program
      programs.lutris =
      {
        enable             = true;
        defaultWinePackage = cfg.defaultWinePackage;
        package            = lutrisPkg;
        protonPackages     = cfg.protonPackages;
        winePackages       = cfg.winePackages;
      };
      # }}}

      # {{{ R/W Config files
      home.activation =
      {
        # {{{ `lutris.conf`
        lutrisConf = overwriteExcept
        {
          target = "${configHome}/lutris/lutris.conf";
          keep   = [ "^migration_version *=" ];

          source = pkgs.writeText "lutris.conf" (lib.generators.toINI { } (lib.mapAttrsRecursive
          (_path: val:
            if builtins.isBool val
            then (if val then "True" else "False")
            else val
          )
          {
            lutris =
            {
              discord_rpc                       = true;
              filter_installed                  = true;
              icon_type_listview                = "banner";
              installer_create_desktop_shortcut = false;
              installer_create_menu_shortcut    = true;
              installer_create_steam_shortcut   = true;
              migration_version                 = 0;
              show_advanced_options             = true;
              view_sorting                      = "installed_at";
              view_type                         = "list";
            };

            services =
            {
              ea_app  = false;
              egs     = false;
              flathub = false;
              gog     = false;
              steam   = false;
              ubisoft = false;
              xdg     = true;
            };
          }));
        };
        # }}}
      };
      # }}}

      # {{{ Config files
      xdg.configFile =
      {
        # {{{ `system.yml`
        "lutris/system.yml".text = lib.generators.toYAML { }
        {
          system =
          {
            env = lib.optionalAttrs cfgNvidia.prime.enable
            {
              __GLX_VENDOR_LIBRARY_NAME          = "nvidia";
              __NV_PRIME_RENDER_OFFLOAD          = 1;
              __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
              __VK_LAYER_NV_optimus              = "NVIDIA_only";
            };

            game_path     = "${gamesDir}/lutris";
            gamemode      = config.custom.programs.gamemode.enable;
            mangohud      = config.custom.programs.mangohud.enable;
            pulse_latency = true;
            terminal_app  = lib.getExe pkgs."${defaultTerminalName}";
          };
        };
        # }}}

        # {{{ `runners/flatpak.yml`
        "lutris/runners/flatpak.yml".text = lib.generators.toYAML { }
        { flatpak.visible_in_side_panel = false; };
        # }}}

        # {{{ `runners/steam.yml`
        "lutris/runners/steam.yml".text = lib.generators.toYAML { }
        { steam.visible_in_side_panel = false; };
        # }}}
      };
      # }}}
    };
    # }}}
  };
  # }}}
}
