# runner: legacyPackages.x86_64-linux.<image>.<name> (nix run .#<image>.<name>)
# base images: ./images.nix
{
  pkgs,
  caliga,
  pins,
  home-manager,
  agenix,
}:
let
  lib = pkgs.lib;
  images = import ./lib/images.nix { inherit pkgs lib caliga; };
  runner = import ./lib/runner.nix { inherit pkgs; };

  # tests/modules/<name>.nix: { modules, bats, tests, host }
  # tests are the names of other tests to merge in
  testConfig = lib.mapAttrs' (
    file: _:
    lib.nameValuePair (lib.removeSuffix ".nix" file) (
      {
        modules = [ ];
        bats = { };
        tests = [ ];
        host = false;
      }
      // import (./modules + "/${file}") { inherit lib home-manager agenix pins; }
    )
  ) (builtins.readDir ./modules);

  mergeTests =
    t:
    let
      included = map (name: mergeTests testConfig.${name}) t.tests;
    in
    {
      modules = t.modules ++ lib.concatMap (test: test.modules) included;
      bats = lib.foldl' (merged: test: merged // test.bats) { } included // t.bats;
      host = t.host || lib.any (test: test.host) included;
    };

  mkBats =
    name: bats:
    pkgs.writeText "${name}.bats" (
      "#!/usr/bin/env bats\n"
      + lib.concatStrings (
        lib.mapAttrsToList (test: body: ''

          @test "${lib.escape [ "\"" ] test}" {
          ${body}
          }
        '') bats
      )
    );

  tests = lib.mapAttrs (_: mergeTests) testConfig;

  mkAggregate =
    image: name: drvs:
    pkgs.writeShellApplication {
      name = "caliga-test-${image}-${name}";
      text = ''
        failed=0
        ${lib.concatMapStrings (drv: ''
          echo "== ${drv.name}"
          ${lib.getExe drv} || failed=1
        '') drvs}
        exit "$failed"
      '';
    };

  mkTest =
    image: imageModule: name: t:
    let
      mk = if t.host then runner.mkLibvirtRunner else runner.mkRunner;
    in
    mk {
      name = "${image}-${name}";
      image = images.mkImage {
        name = "${image}-${name}";
        modules = [ imageModule ] ++ t.modules;
      };
      bats = mkBats name t.bats;
    };
in
{
  legacyPackages = lib.mapAttrs (
    image: imageModule:
    let
      runners = lib.mapAttrs (mkTest image imageModule) tests;
      fast = lib.attrValues (lib.filterAttrs (n: _: !tests.${n}.host) runners);
      all = lib.attrValues runners;
    in
    runners
    // {
      fast = mkAggregate image "fast" fast;
      all = mkAggregate image "all" all;
    }
  ) (import ./images.nix { inherit pins; });
}
