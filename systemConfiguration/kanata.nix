{ ... }:
{
  services.kanata = {
    enable = true;
    keyboards.default = {
      # grab mice too so their motion and the emitted mfwd come from the same
      # "kanata" device, which sway's on_button_down scrolling requires.
      # the thinkpad pointers are left alone: kanata can't relay the touchpad's
      # absolute events, and the trackpoint would lose its native middle-button scroll.
      # "keyboard-mice" skips the rollermouse's pointer interface (it has no keys),
      # hence "any"; the acpi buttons stay ungrabbed so logind still sees them
      extraDefCfg = ''
        linux-device-detect-mode any
        linux-dev-names-exclude (
          "TPPS/2 Elan TrackPoint"
          "ELAN0676:00 04F3:3195 Mouse"
          "ELAN0676:00 04F3:3195 Touchpad"
          "Power Button"
          "Sleep Button"
          "Lid Switch"
        )
      '';
      config = ''
        (defsrc
          lmet muhenkan rctl
          a    s    d
        )

        (defalias
          scroll mfwd
          symbols (layer-while-held symbols)
        )

        (deflayer base
          @scroll @scroll @symbols
          a    s    d
        )

        (deflayer symbols
          _ _ _
          S-lbrc S-9 lbrc
        )
      '';
    };
  };
}
