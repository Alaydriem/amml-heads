# The steps of heads' in-game run, for amml's runner (docs/ingame.md in amml). The local player is the one player of
# the list: the run proves the player list, the face cut, the texture upload, the inline icon and the chat edit. The
# logs are `loader`, `modmanager` and `heads`.

# types one chat line: T opens the chat, then the text and Enter
chat_line() {
  local text="$1" i
  post_key 84
  sleep 1
  for (( i = 0; i < ${#text}; i++ )); do
    post_char "${text:$i:1}" > /dev/null
  done
  post_key 13
  sleep 1
}

# the settings of the run: the defaults, written out
ingame_setup() {
  mkdir -p "$(mod_dir @alaydriem/heads)/config"
  printf 'heads {\n  enabled = true\n  scale = 1.0\n  chat = true\n}\n' > "$(mod_dir @alaydriem/heads)/config/config.hcl"
}

ingame_play() {
  local try
  wait_line modmanager "manager enabled" 180 || true
  wait_line heads "heads enabled" 60 || true
  wait_line heads "heads settings applied enabled=true scale=1 chat=true" 120 || true
  wait_line loader 'top screen name .*hud_screen' 120 || return 0
  sleep 5
  alive || return 0
  echo "--- world join: player list, face, texture, icon"
  wait_line heads "heads player list action=add entries=[1-9]" 30 || true
  wait_line heads "heads face ready source=(skin|persona)" 30 || true
  wait_line heads "heads face uploaded" 30 || true
  wait_line heads "heads chat icon registered" 30 || true
  echo "--- chat line"
  for try in 1 2 3; do
    alive || break
    chat_line "heads proof $try"
    wait_line heads "heads chat line edited" 8 && break
  done
  sleep 2
  shot chat
}

ingame_check() {
  local chat_shape log bad
  # the loader picks the constructor shape of the chat line from the build data
  if entry_resolved GuiMessage.ctorWithFlagWord; then chat_shape="ctor_flag_word"; else chat_shape="ctor"; fi
  check heads "heads enabled features_off=( |\{|$)" "enable with no feature off"
  check heads "heads settings applied enabled=true scale=1 chat=true" "settings applied"
  check heads "heads player list action=add entries=[1-9]" "player list add, at least one entry"
  check heads "heads face ready source=(skin|persona)" "face cut from the skin of the local player"
  check heads "heads face uploaded" "face texture uploaded"
  check heads "heads chat icon registered" "chat icon registered"
  check heads "heads chat line edited" "chat line edited with the face glyph"
  check heads "heads world left faces=0" "world left, faces cleared"
  check loader 'event offered .*"network\.player_list"' "event offered network.player_list"
  check loader 'event offered .*"network\.player_skin"' "event offered network.player_skin"
  check loader 'event offered .*"ui\.locator_bar_icon"' "event offered ui.locator_bar_icon"
  check loader 'event offered .*"ui\.chat_message"' "event offered ui.chat_message"
  check loader 'area adapter .*"ui\.textures"|area offered .*"ui\.textures"' "area ui.textures offered"
  check loader "player list thread" "player list thread"
  check loader "chat message thread" "chat message thread"
  check loader "textures upload done" "textures upload done"
  check loader "inline icon page ready" "inline icon page ready"
  check loader "event offered .*\"ui\.chat_message\".*\"shape\":\"$chat_shape\"" "chat line shape $chat_shape"
  check loader 'textures freed .*world_left' "textures freed at the world leave"
  info "attended checks" "the locator bar face of a second player, scale, skin change, persona, resource pack reload and Alt+Tab are attended checks (status file)"
  for log in loader modmanager heads; do
    bad=$(count_lines "$log" "event not available|area not available|area withdrawn|upload refused|panic")
    if [ "$bad" -eq 0 ]; then ok "no unavailable, withdrawn, refused or panic line in the $log log"; else fail "$bad unavailable, withdrawn, refused or panic lines in the $log log" "$log log"; fi
  done
  [ -f "$out_dir/chat.png" ] && info "screenshot" "$out_dir/chat.png"
  return 0
}
