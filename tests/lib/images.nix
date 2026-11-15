{
  pkgs,
  lib,
  caliga,
}:
{
  mkImage =
    { name, modules }:
    let
      eval = caliga.lib.makeCaligaConfigurations {
        inherit pkgs;
        modules = modules ++ [
          {
            layeredImage.name = "localhost/caliga-tests";
            layeredImage.tag = name;
          }
        ];
      };
    in
    eval.config.build.image;
}
