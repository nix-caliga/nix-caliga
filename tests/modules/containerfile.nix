{ ... }:
{
  modules = [
    (
      { pkgs, ... }:
      {
        caliga.core.containerfile.enable = true;
        caliga.core.containerfile.file = pkgs.writeText "Containerfile" ''
          FROM base
          RUN touch /usr/share/caliga-containerfile
        '';
      }
    )
  ];
  bats = {
    "containerfile - custom file" = "[ -e /usr/share/caliga-containerfile ]";
  };
}
