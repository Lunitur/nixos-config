{ ... }:
{
  flake.homeModules.zathura =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.zathura = {
        enable = true;
        mappings = {
          D = "toggle_page_mode";
          d = "scroll half_down";
          u = "scroll half_up";
        };
        options = {
          font = "Iosevka Bold 13";
          recolor-lightcolor = lib.mkForce "#000000";
          recolor-darkcolor = lib.mkForce "#83B88C";
          # copy selection to system clipboard
          selection-clipboard = "clipboard";
          incremental-search = true;
        };
        package = pkgs.zathura.override { useMupdf = true; };
      };
    };
}
