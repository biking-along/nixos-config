{
  programs.retroarch = {
    enable = true;
    cores = {
      snes9x.enable = true;
      mgba.enable = true;
      mesen.enable = true;
      sameboy.enable = true;
    };
    settings = {
      config_save_on_exit = "true";
      cheevos_enable = "false";
    };
  };
}
