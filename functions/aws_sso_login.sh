#!/usr/bin/env bash

aws_sso_login() {
  local profile="${AWS_DEFAULT_PROFILE}"
  local region="${AWS_DEFAULT_REGION}"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -p|--profile)
        if [[ -z "$2" ]]; then
          echo "Missing value for $1"
          return 1
        fi
        profile="$2"
        shift 2
        ;;
      -r|--region)
        if [[ -z "$2" ]]; then
          echo "Missing value for $1"
          return 1
        fi
        region="$2"
        shift 2
        ;;
      *)
        echo "Unknown argument: $1"
        echo "Usage: aws_sso_login [-p|--profile <profile>] [-r|--region <region>]"
        return 1
        ;;
    esac
  done

  # Clear any existing AWS login information and reset the "basics"
  unset AWS_ACCESS_KEY_ID AWS_CREDENTIAL_EXPIRATION AWS_PROFILE AWS_REGION AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
  export AWS_PROFILE="$profile"
  export AWS_REGION="$region"

  # Trigger the SSO login
  aws sso login

  # Export the current credentials in environment format (no export statements)
  local creds
  creds="$(aws configure export-credentials --format env-no-export)"

  # Grab each value from the exported credentials
  local key secret token
  key="$(echo "$creds" | grep AWS_ACCESS_KEY_ID | sed 's/^AWS_ACCESS_KEY_ID=//')"
  secret="$(echo "$creds" | grep AWS_SECRET_ACCESS_KEY | sed 's/^AWS_SECRET_ACCESS_KEY=//')"
  token="$(echo "$creds" | grep AWS_SESSION_TOKEN | sed 's/^AWS_SESSION_TOKEN=//')"

  # Set the current session's values explicitly using the exported values
  aws configure set profile "$profile"
  aws configure set region "$region"
  aws configure set aws_access_key_id "$key"
  aws configure set aws_secret_access_key "$secret"
  aws configure set aws_session_token "$token"
  echo "AWS credentials synced"
}
