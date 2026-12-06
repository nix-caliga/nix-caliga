{ ... }:
{
  modules = [
    {
      caliga.core.etc-usr.enable = true;

      environment.etc."mode" = {
        text = ''
          test
        '';
        mode = "0751";
      };

      environment.etc."ownership" = {
        text = ''
          test
        '';
        mode = "0755";
        uid = 5;
        gid = 6;
      };

      environment.usr."share/caliga-test/usr-file".text = "usr";
    }
  ];
  bats = {
    "etc_usr - etc mode" = ''
      [ "$(stat -c %a /etc/mode)" = 751 ]
      grep -x test /etc/mode
    '';
    "etc_usr - ownership by uid/gid" = ''[ "$(stat -c '%u:%g' /etc/ownership)" = 5:6 ]'';
    "etc_usr - usr symlink" = ''
      [ -L /usr/share/caliga-test/usr-file ]
      grep -x usr /usr/share/caliga-test/usr-file
    '';
  };
}
