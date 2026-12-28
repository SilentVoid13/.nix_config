inputs:
{ pkgs, ... }:
let
  jiejie-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "jiejie.nvim";
    version = inputs.jiejie-nvim.shortRev;
    src = inputs.jiejie-nvim;
  };
in
{
  programs.nixvim = {
    extraPlugins = [ jiejie-nvim ];

    globals.jiejie_config = {
      log_revisions = 20;
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>js";
        action = "<cmd>J<CR>";
      }
    ];
  };
}
