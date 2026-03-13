#popclip
name: 收词
identifier: com.maoxx.popclip.wordbook
description: Save the selected word to a local wordbook file and sync to Anki.
icon: symbol:bookmark.fill
requirements: [text]
after: show-status
interpreter: /bin/zsh
shell script: |
  "__INSTALL_ROOT__/scripts/save_word.sh" "$POPCLIP_TEXT"
