#!/usr/bin/env bash

get_local_password() {
  local password
  local password_path

  password_path="$HOME/.cache/local-password.txt"
  if [[ -e "$password_path" ]]; then
    password=$(<"$password_path")
    password="${password//$'\n'/}"
    password="${password//$'\r'/}"
  else
    password=$(op item get 'Microsoft (EFM)' --vault Work --fields newpasswd --reveal)
    echo "$password" > "$password_path"
  fi
  echo "$password"
}
