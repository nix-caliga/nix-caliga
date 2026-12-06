{ ... }:
{
  modules = [
    (
      { pkgs, ... }:
      {
        caliga.core.etc-usr.enable = true;
        caliga.core.users.enable = true;
        caliga.core.systemd.enable = true;
        caliga.core.tmpfiles.enable = true;

        environment.systemPackages = [ pkgs.shadow ];

        users.groups.caliga-group.gid = 1500;
        users.users.caliga-test = {
          isNormalUser = true;
          uid = 1500;
          initialPassword = "test";
          extraGroups = [ "caliga-group" ];
        };

        environment.etc."ownership" = {
          text = ''
            test
          '';
          mode = "0755";
          user = "caliga-test";
          group = "caliga-group";
        };
      }
    )
  ];
  bats = {
    "users - passwd" = ''
      [ -f /etc/passwd ] && [ ! -L /etc/passwd ]
      grep -q '^caliga-test:x:1500:' /etc/passwd
    '';
    "users - password set and unlocked" = ''[[ "$(getent shadow caliga-test | cut -d: -f2)" == '$'* ]]'';
    "users - home dir" = ''[ "$(stat -c %U ~caliga-test)" = caliga-test ]'';
    "users - group" = "id -nG caliga-test | grep -w caliga-group";
    "users - etc ownership by user/group name" = ''[ "$(stat -c '%U:%G' /etc/ownership)" = caliga-test:caliga-group ]'';
    "users - useradd" = ''
      useradd caliga-manual
      id caliga-manual
      userdel caliga-manual
    '';
    "users - check files" = ''
      pwck -r
    '';
  };
}
