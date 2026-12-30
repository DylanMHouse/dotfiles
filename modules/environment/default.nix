{ config, ... }:

{
  environment.sessionVariables = {
    NXF_HOME = "${config.xdg.data.directory}/nextflow";
    NXF_TEMP = "${config.xdg.data.directory}/nextflow/temp";
    NXF_WORK = "${config.xdg.data.directory}/nextflow/work";
  };

  # Fish sources this from config/fish/config.fish after linking its dotfiles.
  xdg.config.files."hjem/env.fish".text = ''
    source ${config.environment.loadEnv}
  '';
}
