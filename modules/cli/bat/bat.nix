{ self, ... }:
{
  flake.homeModules.bat =
    {
      pkgs,
      osConfig,
      ...
    }:
    let
      c = self.lib.theme.mkColors osConfig.my.colorscheme;

      # TextMate theme that follows nightfox's syntax spec and highlight groups
      # (lua/nightfox/group/syntax.lua and group/modules/treesitter.lua) instead
      # of Catppuccin's scope map, so it matches nvim carbonfox as closely as
      # bat's scopes allow.
      themeText = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>name</key>
          <string>carbonfox</string>
          <key>semanticClass</key>
          <string>theme.dark.carbonfox</string>
          <key>colorSpaceName</key>
          <string>sRGB</string>
          <key>settings</key>
          <array>
            <dict>
              <key>settings</key>
              <dict>
                <key>background</key><string>${c.bg1.hex}</string>
                <key>foreground</key><string>${c.fg1.hex}</string>
                <key>caret</key><string>${c.fg1.hex}</string>
                <key>lineHighlight</key><string>${c.bg3.hex}</string>
                <key>selection</key><string>${c.sel0.hex}</string>
                <key>gutter</key><string>${c.bg1.hex}</string>
                <key>gutterForeground</key><string>${c.fg3.hex}</string>
                <key>misspelling</key><string>${c.red.hex}</string>
                <key>accent</key><string>${c.magenta.hex}</string>
              </dict>
            </dict>

            <dict>
              <key>scope</key><string>comment, punctuation.definition.comment</string>
              <key>settings</key><dict><key>foreground</key><string>${c.comment.hex}</string><key>fontStyle</key><string>italic</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>punctuation, punctuation.separator, punctuation.accessor, meta.brace</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg2.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>keyword.operator</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg2.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>keyword, keyword.other, keyword.control</string>
              <key>settings</key><dict><key>foreground</key><string>${c.magenta.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>keyword.declaration.function, storage.type.function, keyword.function</string>
              <key>settings</key><dict><key>foreground</key><string>${c.magenta.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>keyword.control.conditional, keyword.control.loop, keyword.control.repeat</string>
              <key>settings</key><dict><key>foreground</key><string>${c.magenta_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>keyword.control.import, keyword.control.directive, keyword.other.import, meta.preprocessor</string>
              <key>settings</key><dict><key>foreground</key><string>${c.pink_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>keyword.other.unit</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>todo, keyword.other.todo</string>
              <key>settings</key><dict><key>foreground</key><string>${c.bg1.hex}</string><key>background</key><string>${c.blue.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>storage, storage.type, storage.modifier</string>
              <key>settings</key><dict><key>foreground</key><string>${c.yellow.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>entity.name.type, entity.name.class, meta.type, entity.other.inherited-class</string>
              <key>settings</key><dict><key>foreground</key><string>${c.yellow.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>support.type, support.class</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>entity.name.namespace, entity.name.module</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan_bright.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>string, string.quoted, string.template, punctuation.definition.string, constant.character</string>
              <key>settings</key><dict><key>foreground</key><string>${c.green.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>string.regexp, constant.other.character-class.regexp, constant.other.character-class</string>
              <key>settings</key><dict><key>foreground</key><string>${c.yellow_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>constant.character.escape</string>
              <key>settings</key><dict><key>foreground</key><string>${c.yellow_bright.hex}</string><key>fontStyle</key><string>bold</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>string.other.link, markup.underline.link, meta.link</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange_bright.hex}</string><key>fontStyle</key><string>underline</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>constant.numeric</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>constant.language</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>constant, constant.other</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>support.constant, variable.other.constant</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange_bright.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>entity.name.function, variable.function</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>support.function</string>
              <key>settings</key><dict><key>foreground</key><string>${c.red.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>variable, variable.other</string>
              <key>settings</key><dict><key>foreground</key><string>${c.white.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>variable.parameter</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>variable.other.member, variable.other.property, meta.property, meta.object-literal.key, support.type.property-name</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>variable.language, variable.language.this, variable.language.self</string>
              <key>settings</key><dict><key>foreground</key><string>${c.red.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>source.nix entity.other.attribute-name.multipart.nix, source.nix entity.other.attribute-name.single.nix</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>source.nix variable.parameter.name.nix</string>
              <key>settings</key><dict><key>foreground</key><string>${c.white.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>entity.name.tag</string>
              <key>settings</key><dict><key>foreground</key><string>${c.magenta.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>text.html entity.other.attribute-name, text.xml entity.other.attribute-name</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue_bright.hex}</string><key>fontStyle</key><string>italic</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>punctuation.definition.tag</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan_bright.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>meta.annotation, entity.name.function.decorator, punctuation.decorator, punctuation.definition.annotation</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>invalid.illegal</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg1.hex}</string><key>background</key><string>${c.red.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>invalid.broken</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg1.hex}</string><key>background</key><string>${c.magenta.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>deprecated, invalid.deprecated</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg3.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>markup.heading, entity.name.section</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue_bright.hex}</string><key>fontStyle</key><string>bold</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.bold</string>
              <key>settings</key><dict><key>foreground</key><string>${c.red.hex}</string><key>fontStyle</key><string>bold</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.italic</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg1.hex}</string><key>fontStyle</key><string>italic</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.underline</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg1.hex}</string><key>fontStyle</key><string>underline</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.quote</string>
              <key>settings</key><dict><key>foreground</key><string>${c.fg2.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.raw, markup.raw.inline</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan.hex}</string><key>fontStyle</key><string>italic</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.raw.block</string>
              <key>settings</key><dict><key>foreground</key><string>${c.pink.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.list, punctuation.definition.list</string>
              <key>settings</key><dict><key>foreground</key><string>${c.cyan_bright.hex}</string></dict>
            </dict>

            <dict>
              <key>scope</key><string>markup.inserted, markup.inserted.diff</string>
              <key>settings</key><dict><key>foreground</key><string>${c.green.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.deleted, markup.deleted.diff</string>
              <key>settings</key><dict><key>foreground</key><string>${c.red.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>markup.changed, markup.changed.diff</string>
              <key>settings</key><dict><key>foreground</key><string>${c.yellow.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>meta.diff.header, meta.diff.header.from-file, meta.diff.header.to-file</string>
              <key>settings</key><dict><key>foreground</key><string>${c.blue.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>meta.diff.range</string>
              <key>settings</key><dict><key>foreground</key><string>${c.orange_bright.hex}</string></dict>
            </dict>
            <dict>
              <key>scope</key><string>meta.diff.index</string>
              <key>settings</key><dict><key>foreground</key><string>${c.pink_bright.hex}</string></dict>
            </dict>
          </array>
        </dict>
        </plist>
      '';
    in
    {
      programs.bat = {
        enable = true;
        config.theme = "carbonfox";
        themes.carbonfox = {
          src = pkgs.writeTextDir "carbonfox.tmTheme" themeText;
          file = "carbonfox.tmTheme";
        };
      };
    };
}
