#include "wireless.h"

bool rgb_matrix_indicators_user(void) {
  if (rawhid_state.rgb_control) {
    return false;
  }
  if (rgb_matrix_get_flags() == LED_FLAG_NONE) {
    rgb_matrix_set_color_all(0, 0, 0);
  }
  return true;
}

bool process_record_user(uint16_t keycode, keyrecord_t *record) {
  if (keycode == BAT_LVL) {
    if (record->event.pressed) {
      if (zsa_wireless_battery_fresh()) {
        send_string("l");
        send_string(get_u8_str(zsa_wireless_battery_soc(), ' '));
        send_string(" r");
        send_string(get_u8_str(zsa_wireless_battery_right_soc(), ' '));
      } else {
        send_string("bat ?");
      }
    }
    return false;
  }
  return true;
}
