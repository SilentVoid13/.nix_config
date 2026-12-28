{ self, ... }:
{
  flake.modules.homeManager.jj =
    {
      ...
    }:
    let
      personal = self.myconf.git.personal;
      work = self.myconf.git.work;
    in
    {
      programs.jujutsu = {
        enable = true;
        settings = {
          user = {
            name = personal.name;
            email = personal.email;
          };

          signing = {
            behavior = "drop";
            backend = "ssh";
            key = personal.key;
            backends.ssh.program = "op-ssh-sign";
          };
          revsets.git-sign-on-push = "~signed() & mine()"; # sign at push time instead

          # auto setup remote branch
          remotes.origin.auto-track-created-bookmarks = "*";

          ui = {
            # default-command = "log";
            bookmark-list-sort-keys = [ "committer-date-" ];
            editor = "nvim";
          };

          "--scope" = [
            {
              "--when".repositories = [ "~/H/r" ]; # adjust to where work repos live
              user = {
                name = work.name;
                email = work.email;
              };
              signing.key = work.key;
            }
          ];
        };
      };

      # sets ui.pager = delta and ui.diff-formatter = ":git"
      programs.delta.enableJujutsuIntegration = true;
    };
}
