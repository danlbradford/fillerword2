#!/usr/bin/env bash
export AGENT_MAIL_PROJECT='/home/ubuntu/Projects/FillerWord2'
export AGENT_MAIL_AGENT='WhitePond'
export AGENT_MAIL_URL='http://127.0.0.1:8765/mcp/'
export AGENT_MAIL_TOKEN='a7246be52882d5d10f065d5747f690520cff1fe25acf79ca49a4172853cf0221'
export AGENT_MAIL_INTERVAL='120'
exec '/home/ubuntu/Projects/FillerWord2/.codex/hooks/notify_inbox.sh' "$@"
