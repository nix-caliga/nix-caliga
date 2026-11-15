{ home-manager, ... }:
{
  # home-manager needs the nix daemon and users
  tests = [
    "users"
    "nix_daemon"
  ];
  modules = [
    (
      { pkgs, ... }:
      {
        imports = [ home-manager.nixosModules.home-manager ];

        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.caliga-test = {
          home.stateVersion = "26.05";
          home.file."caliga-hm-test".text = "hello";
          home.packages = [ pkgs.figlet ];
          programs.git = {
            enable = true;
            settings.user.name = "Caliga Test";
          };
        };
      }
    )
  ];
  bats = {
    "home-manager - activation service" = ''
      for _ in {1..10}; do systemctl is-active -q 'home-manager-caliga\x2dtest.service' && break; sleep 1; done
      systemctl is-active 'home-manager-caliga\x2dtest.service'
    '';
    "home-manager - home.file" = "grep -x hello ~caliga-test/caliga-hm-test";
    "home-manager - program config" = ''grep "Caliga Test" ~caliga-test/.config/git/config'';
    "home-manager - package in user PATH" = "runuser -l caliga-test -c 'figlet hi'";
    "home-manager - package not in root PATH" = "! command -v figlet";
  };
}
