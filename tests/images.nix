# base images for running tests on at legacyPackages.x86_64-linux.<image>.<test> (nix run .#<image>.<test>)
{ pins }:
{
  fedora-bootc =
    { pkgs, ... }:
    {
      layeredImage.fromImage = pkgs.dockerTools.pullImage pins.fedora-bootc.mirror."44";

      caliga.os = "fedora";
      environment.systemPackages = [ pkgs.bats ];
      system.stateVersion = "25.11";
    };

  almalinux =
    { pkgs, ... }:
    {
      layeredImage.fromImage = pkgs.dockerTools.pullImage pins.almalinux."10";

      caliga.os = "fedora";
      environment.systemPackages = [ pkgs.bats ];
      system.stateVersion = "25.11";
    };
}
