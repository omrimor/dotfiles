#!/bin/bash
# macOS settings, one per row: domain | key | type | value
#   macos.sh          apply them
#   macos.sh --check  only report rows that differ
set -uo pipefail

settings() {
  grep -vE '^ *(#|$)' <<'ROWS'
# From the old Mac
-g | KeyRepeat | int | 2
-g | InitialKeyRepeat | int | 15
-g | AppleInterfaceStyle | string | Dark
-g | com.apple.swipescrolldirection | bool | 0
-g | com.apple.trackpad.scaling | float | 2
com.apple.dock | autohide | bool | 1
com.apple.dock | orientation | string | left
com.apple.dock | tilesize | int | 30
com.apple.finder | FXPreferredViewStyle | string | Nlsv
# New. Delete a row to keep the macOS default.
-g | ApplePressAndHoldEnabled | bool | 0
-g | AppleShowAllExtensions | bool | 1
-g | NSAutomaticDashSubstitutionEnabled | bool | 0
-g | NSAutomaticQuoteSubstitutionEnabled | bool | 0
-g | NSWindowShouldDragOnGesture | bool | 1
com.apple.dock | autohide-delay | float | 0
com.apple.dock | mru-spaces | bool | 0
com.apple.finder | ShowPathbar | bool | 1
ROWS
}

different=0
failed=0
while IFS='|' read -r domain key type value; do
  read -r domain <<<"$domain"; read -r key <<<"$key"; read -r type <<<"$type"; read -r value <<<"$value"
  now=$(defaults read "$domain" "$key" 2>/dev/null || echo unset)
  [[ $now == "$value" ]] && continue
  different=1
  echo "$domain $key: $now -> $value"
  [[ ${1:-} == --check ]] && continue
  # defaults prints a bool as 0 or 1, but only accepts true or false
  if [[ $type == bool ]]; then [[ $value == 1 ]] && value=true || value=false; fi
  defaults write "$domain" "$key" "-$type" "$value" || failed=1
done < <(settings)
[[ ${1:-} == --check ]] && exit $different

killall Dock Finder 2>/dev/null
echo "Log out and in once for the keyboard and trackpad settings."

# Touch ID for sudo. This file survives macOS updates.
if ! grep -qs '^auth.*pam_tid' /etc/pam.d/sudo_local; then
  sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null
fi
exit $failed
