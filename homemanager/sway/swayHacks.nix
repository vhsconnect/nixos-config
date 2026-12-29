let
  hacks = {
    kanataScroll = {
      description = "kanata holds BTN_EXTRA (276) while the scroll key is down";
      config = ''
        input "1:1:kanata" {
            xkb_layout us,se
            xkb_variant altgr-intl
            xkb_options ctrl:nocaps
            repeat_delay 250
            repeat_rate 30
            scroll_method on_button_down
            scroll_button 276
        }
      '';
    };

    swallowScrollClick = {
      description = "releasing the scroll key without scrolling emits a BTN_EXTRA click, which would focus the window under the pointer";
      config = ''
        bindsym --whole-window --input-device=1:1:kanata BTN_EXTRA nop
        bindsym --whole-window --input-device=1:1:kanata Mod1+BTN_EXTRA nop
        bindsym --whole-window --input-device=1:1:kanata Shift+BTN_EXTRA nop
        bindsym --whole-window --input-device=1:1:kanata Mod1+Shift+BTN_EXTRA nop
      '';
    };
  };
in
builtins.concatStringsSep "\n" (
  map (hack: "# ${hack.description}\n${hack.config}") (builtins.attrValues hacks)
)
