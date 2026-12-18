{ self, inputs, ... }:
{
  nixpkgs.overlays = [ inputs.obsidian-extensions.overlays.default ];

  flake.modules.homeManager.obsidian = { pkgs, ... }: {
    programs.obsidian = {
      enable = true;
      vaults.vault-test = {
        enable = true;
        target = "/home/${self.myconf.username}/vault-test";
      };
      defaultSettings = {
        app = {
          alwaysUpdateLinks = true;
          attachmentFolderPath = "Resources/Attachments";
          pdfExportSettings = {
            downscalePercent = 100;
            landscape = false;
            margin = "0";
            pageSize = "A4";
          };
          showLineNumber = false;
          showUnsupportedFiles = true;
          smartIndentList = true;
          spellcheckLanguages = null;
          useTab = false;
          userIgnoreFilters = [
            "Resources/Excalidraw/"
          ];
          vimMode = true;
        };
        appearance = {
          accentColor = "";
          baseFontSize = 13;
          enabledCssSnippets = [
            "simple-task-checkboxes"
          ];
          interfaceFontFamily = "IBM Plex Sans,Inter";
          monospaceFontFamily = "";
          showRibbon = true;
          textFontFamily = "IBM Plex Sans,Inter,Source Sans 3,Merriweather,Intel One Mono,DejaVuSansM Nerd Font,Iosevka Nerd Font Mono";
          theme = "obsidian";
          translucency = false;
        };
        corePlugins = [
          "backlink"
          "bases"
          "bookmarks"
          "canvas"
          "command-palette"
          "daily-notes"
          "editor-status"
          "file-explorer"
          "file-recovery"
          "footnotes"
          "global-search"
          "graph"
          "note-composer"
          "outgoing-link"
          "outline"
          "page-preview"
          "properties"
          "switcher"
          "tag-pane"
          "templates"
          "word-count"
          "workspaces"
        ];
        communityPlugins = with pkgs.obsidianPlugins; [
          obsidian-vimrc-support
          obsidian-excalidraw-plugin
          templater-obsidian
          float-search
        ];
        hotkeys = {
          "app:reload" = [
            {
              key = "C";
              modifiers = [
                "Mod"
                "Shift"
              ];
            }
          ];
          "editor:open-search-replace" = [
            {
              key = "H";
              modifiers = [
                "Mod"
                "Shift"
              ];
            }
          ];
          "templater-obsidian:Resources/Templates/Scripts/jump_goal.md" = [
            {
              key = "G";
              modifiers = [
                "Mod"
              ];
            }
          ];
          "templater-obsidian:insert-templater" = [
            {
              key = "E";
              modifiers = [
                "Alt"
              ];
            }
          ];
          "workspace:goto-tab-1" = [
            {
              key = "1";
              modifiers = [
                "Mod"
              ];
            }
          ];
          "workspace:goto-tab-2" = [
            {
              key = "2";
              modifiers = [
                "Mod"
              ];
            }
          ];
          "workspace:goto-tab-3" = [
            {
              key = "3";
              modifiers = [
                "Mod"
              ];
            }
          ];
          "workspace:goto-tab-4" = [
            {
              key = "4";
              modifiers = [
                "Mod"
              ];
            }
          ];
        };
        extraFiles = {
          "obsidian.vimrc" = {
            source = ./_files/.obsidian.vimrc;
            target = "../.obsidian.vimrc";
          };
        };
      };
    };
  };
}
