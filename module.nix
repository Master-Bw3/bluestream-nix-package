packages:
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.bluestream;
in
{
  options.services.bluestream = {
    enable = lib.mkEnableOption "Enable Module";
    package = lib.mkPackageOption packages.${pkgs.system} "bluestream" { };
    env-path = lib.mkOption {
      type = lib.types.string;
      default = "/var/lib/bluestream/.env";
      description = ".env file path";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.bluestream = {
      wantedBy = [ "multi-user.target" ];
      description = "Start the bluestream server.";

      serviceConfig = {
        Type = "simple";
        StateDirectory = "bluestream";
        ExecStart = "${cfg.package}/bin/bluestream";
        Restart = "always";
        User = "bluestream";
        Group = "bluestream";
        Environment = "\"DENO_DIR=/var/lib/bluestream/deno_cache\" \"BLUESTREAM_ENV=${cfg.env-path}\"";
      };
    };

    users.users.bluestream = {
      group = "bluestream";
      isSystemUser = true;
    };
    users.groups.bluestream = { };

    system.activationScripts.createDenoCacheDir = ''
      mkdir -p /var/lib/bluestream/deno_cache
      chown bluestream:bluestream /var/lib/bluestream/deno_cache
      chmod 700 /var/lib/bluestream/deno_cache
    '';
  };
}
