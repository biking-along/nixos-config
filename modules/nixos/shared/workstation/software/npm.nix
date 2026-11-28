{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.modules.shared.workstation.npm;
in {
  options.modules.shared.workstation.npm.enable = mkOption {
    default = false;
    type = types.bool;
    description = ''
      Enable npm.
    '';
  };
  config = mkIf cfg.enable {
    programs.npm = {
      enable = true;
    };
  };
}
