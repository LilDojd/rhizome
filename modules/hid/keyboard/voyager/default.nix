{ inputs, ... }:
{
  flake-file.inputs.keynix = {
    url = "github:LilDojd/keynix";
    inputs = {
      flake-parts.follows = "flake-parts";
      nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [ inputs.keynix.flakeModules.default ];

  flake.modules.nixos.foundation.imports = [ inputs.keynix.nixosModules.default ];

  nixpkgs.overlays = [
    (_: prev: {
      # TODO: drop once nixpkgs libftdi1 builds its Python bindings on Darwin
      libftdi1 = prev.libftdi1.overrideAttrs (old: {
        cmakeFlags =
          old.cmakeFlags ++ prev.lib.optional prev.stdenv.hostPlatform.isDarwin "-DLINK_PYTHON_LIBRARY=OFF";
      });
    })
  ];

  perSystem.keynix.qmk.keyboards.voyager =
    { config, ... }:
    {
      source = inputs.keynix.sources.zsa;
      keyboard = "zsa/wireless_voyager";
      layout = "LAYOUT_voyager";

      modules = [
        "zsa/oryx"
        "zsa/navigator_trackball"
        "zsa/navigator_trackpad"
        "zsa/automouse"
        "zsa/defaults"
        "zsa/wireless"
      ];

      rules = {
        CONSOLE_ENABLE = false;
        COMMAND_ENABLE = false;
        SPACE_CADET_ENABLE = false;
        ORYX_ENABLE = true;
        RGB_MATRIX_CUSTOM_KB = true;
        LAYER_LOCK_ENABLE = true;
        PRECISION_TRACKPAD_ENABLE = true;
        PRECISION_TRACKPAD_DRIVER = "navigator_trackpad";
      };

      defines = {
        USB_SUSPEND_WAKEUP_DELAY = 0;
        LAYER_STATE_8BIT = true;
        RGB_MATRIX_STARTUP_SPD = 60;

        TAPPING_TERM = 150;
        PERMISSIVE_HOLD = true;
        CHORDAL_HOLD = true;
        FLOW_TAP_TERM = 180;

        AUTOMOUSE_LAYER = config.layerIndex.mouse;
        AUTOMOUSE_DELAY = 60;
        AUTOMOUSE_TIMEOUT_TRACKPAD = 450;
        AUTOMOUSE_TIMEOUT_TRACKBALL = 150;
        AUTOMOUSE_ONESHOT_TIMEOUT_TRACKBALL = 800;
        AUTOMOUSE_THRESHOLD = 10;
        AUTOMOUSE_SCROLL_THRESHOLD = "AUTOMOUSE_THRESHOLD / NAVIGATOR_SCROLL_DIVIDER";
        AUTOMOUSE_ONESHOT_TRACKBALL = "true";
        AUTOMOUSE_ONESHOT_TRACKPAD = "false";
        NAVIGATOR_SCROLL_DIVIDER = 50;
        NAVIGATOR_DRAG_SCROLL_LAYERS = "{${toString config.layerIndex.low}}";
      };

      aliases = {
        GUI_A = "MT(MOD_LGUI, KC_A)";
        ALT_S = "MT(MOD_LALT, KC_S)";
        SFT_D = "MT(MOD_LSFT, KC_D)";
        CTL_F = "MT(MOD_LCTL, KC_F)";
        CTL_J = "MT(MOD_RCTL, KC_J)";
        SFT_K = "MT(MOD_RSFT, KC_K)";
        ALT_L = "MT(MOD_RALT, KC_L)";
        GUI_SC = "MT(MOD_RGUI, KC_SCLN)";
        CTL_4 = "MT(MOD_RCTL, KC_4)";
        SFT_5 = "MT(MOD_RSFT, KC_5)";
        ALT_6 = "MT(MOD_RALT, KC_6)";
        GUI_MN = "MT(MOD_RGUI, KC_MINS)";

        CPI_DN = "NAVIGATOR_DEC_CPI";
        CPI_UP = "NAVIGATOR_INC_CPI";
        AIM = "NAVIGATOR_AIM";
        SCR_DRG = "DRAG_SCROLL";
        LMB = "KC_MS_BTN1";
        RMB = "KC_MS_BTN2";
        MMB = "KC_MS_BTN3";
        BACK = "LGUI(KC_LBRC)";
        FWD = "LGUI(KC_RBRC)";
        RGB_NXT = "RGB_MODE_FORWARD";
      };

      layers = [
        {
          name = "base";
          keys = ''
            KC_GRV  1      2      3      4      5          6      7      8       9      0       KC_DEL
            KC_ESC  Q      W      E      R      T          Y      U      I       O      P       KC_BSPC
            KC_TAB  GUI_A  ALT_S  SFT_D  CTL_F  G          H      CTL_J  SFT_K   ALT_L  GUI_SC  KC_QUOT
            KC_LSFT Z      X      C      V      B          N      M      KC_COMM KC_DOT KC_SLSH KC_LBRC
                                      MO(LOW)  KC_SPC      KC_ENT  MO(HIGH)
          '';
        }
        {
          name = "low";
          keys = ''
            F11  F1      F2      F3      F4      F5           F6      F7    F8    F9    F10     F12
            ___  KC_PGUP KC_HOME KC_UP   KC_END  KC_LPRN      KC_RPRN 7     8     9     KC_EQL  KC_PLUS
            ___  KC_PGDN KC_LEFT KC_DOWN KC_RGHT KC_LBRC      KC_RBRC CTL_4 SFT_5 ALT_6 GUI_MN  KC_DOT
            ___  KC_EQL  KC_MINS KC_PLUS KC_LCBR KC_RCBR      xxx     1     2     3     KC_ASTR KC_SLSH
                                              ___  ___        0  MO(ADJ)
          '';
        }
        {
          name = "high";
          keys = ''
            ___  ___     ___     ___     ___     ___          ___     ___     ___     ___     ___     ___
            ___  KC_EXLM KC_AT   KC_HASH KC_DLR  KC_PERC      KC_CIRC KC_BSLS KC_PIPE KC_AMPR KC_PLUS ___
            ___  KC_GRV  KC_LALT KC_LSFT KC_LCTL KC_QUOT      KC_LEFT KC_DOWN KC_UP   KC_RGHT KC_UNDS ___
            ___  KC_TILD xxx     xxx     xxx     KC_SCLN      KC_LT   KC_GT   xxx     TO(READING) xxx KC_RBRC
                                          MO(ADJ)  ___        ___  ___
          '';
        }
        {
          name = "adj";
          keys = ''
            QK_BOOT RGB_TOG RGB_NXT RGB_VAD RGB_VAI xxx          xxx  xxx  xxx  xxx  xxx  ZSA_SHP
            xxx     KC_CAPS BT_MENU KC_VOLU xxx     xxx          xxx  F7   F8   F9   F12  xxx
            xxx     xxx     KC_MPRV KC_VOLD KC_MNXT KC_MPLY      xxx  F4   F5   F6   F11  xxx
            xxx     xxx     xxx     KC_MUTE xxx     BAT_LVL      xxx  F1   F2   F3   F10  xxx
                                                  ___  ___       ___  ___
          '';
        }
        {
          name = "mouse";
          keys = ''
            CPI_DN CPI_UP  ___  ___        ___        ___          ___ ___ ___ ___ ___     ___
            ___    ___     ___  MMB        ___        AIM          ___ ___ MMB ___ ___     ___
            ___    ___     ___  RMB        LMB        SCR_DRG      ___ ___ LMB RMB SCR_DRG ___
            ___    ___     ___  LGUI(KC_C) LGUI(KC_V) ___          ___ ___ ___ ___ ___     ___
                                                 ___  ___          ___ ___
          '';
        }
        {
          name = "reading";
          keys = ''
            xxx      xxx xxx xxx xxx xxx      xxx  xxx     xxx xxx      xxx     xxx
            TO(BASE) xxx xxx xxx xxx xxx      BACK KC_PGUP MMB KC_PGDN  FWD     xxx
            xxx      xxx xxx xxx xxx xxx      AIM  xxx     LMB RMB      SCR_DRG xxx
            xxx      xxx xxx xxx xxx xxx      xxx  xxx     xxx TO(BASE) xxx     xxx
                                 xxx xxx      AIM  xxx
          '';
        }
      ];

      chordalHoldLayout = ''
        L L L L L L    R R R R R R
        L L L L L L    R R R R R R
        L L L L L L    R R R R R R
        L L L L L L    R R R R R R
                * *    * *
      '';

      customKeycodes = [ "BAT_LVL" ];
      extraC = builtins.readFile ./keymap.c;
    };
}
