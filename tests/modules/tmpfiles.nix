{ ... }:
{
  modules = [
    {
      # tmpfiles.packages are linked via environment.usr
      caliga.core.etc-usr.enable = true;
      caliga.core.tmpfiles.enable = true;

      systemd.tmpfiles.rules = [ "D /var/tmp/caliga 0755 root root -" ];
      systemd.tmpfiles.settings.sample = {
        "/var/tmp/sample".d = {
          mode = "0755";
        };
      };
    }
  ];
  bats = {
    "tmpfiles - rules directory" = "[ -d /var/tmp/caliga ]";
    "tmpfiles - settings directory" = "[ -d /var/tmp/sample ]";
  };
}
