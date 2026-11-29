{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.modules.shared.workstation.software.npm;
in {
  options.modules.shared.workstation.software.npm.enable = mkOption {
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
