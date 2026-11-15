{
  inputs = {
    nix-caliga.url = "path:..";
    nix-caliga.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    bootc-image-prefetcher.url = "github:nix-caliga/bootc-image-prefetcher";
  };

  outputs =
    {
      nixpkgs,
      nix-caliga,
      bootc-image-prefetcher,
      ...
    }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      tests = import ./default.nix {
        inherit pkgs;
        caliga = nix-caliga;
        pins = bootc-image-prefetcher.pins;
      };
    in
    {
      legacyPackages.x86_64-linux = tests.legacyPackages;
    };
}
