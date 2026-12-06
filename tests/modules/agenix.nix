{ agenix, ... }:
{
  tests = [ "users" ];
  modules = [
    (
      { pkgs, ... }:
      let
        # both keypair and secret in the store
        secrets = pkgs.runCommand "agenix-test-secrets" { nativeBuildInputs = [ pkgs.age ]; } ''
          mkdir $out
          age-keygen -o $out/key
          echo hello | age -r "$(age-keygen -y $out/key)" -o $out/test.age
        '';
      in
      {
        imports = [ agenix.nixosModules.default ];

        environment.etc."agenix-test-key".source = "${secrets}/key";
        age.identityPaths = [ "/etc/agenix-test-key" ];
        age.secrets.test.file = "${secrets}/test.age";
      }
    )
  ];
  bats = {
    "agenix - secret decrypted" = "grep -x hello /run/agenix/test";
  };
}
