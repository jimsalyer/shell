#!/usr/bin/env bash

oracle_login() {
  kinit -f "$USERNAME" "$(get_local_password)"
}
