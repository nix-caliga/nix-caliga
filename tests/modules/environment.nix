{ ... }:
{
  modules = [
    (
      { lib, ... }:
      lib.mkMerge [
        {
          caliga.core.etc-usr.enable = true;

          environment.sessionVariables = {
            CALIGA_SESSION = "session";
            CALIGA_NULL = "1";
          };

          environment.variables.CALIGA_LIST = [
            "/a"
            "/b"
            "/c"
          ];

          environment.extraInit = ''
            export CALIGA_INIT="init"
          '';
        }
        {
          environment.sessionVariables = {
            CALIGA_NULL = lib.mkForce null;
          };
        }
      ]
    )
  ];
  bats = {
    "environment - sessionVariables in login shell" = ''[ "$(bash --login -c 'echo $CALIGA_SESSION')" = session ]'';
    "environment - null variable is unset" = "! bash --login -c 'printenv CALIGA_NULL'";
    "environment - list variables" = ''[ "$(bash --login -c 'echo $CALIGA_LIST')" = /a:/b:/c ]'';
    "environment - extraInit" = ''[ "$(bash --login -c 'echo $CALIGA_INIT')" = init ]'';
  };
}
