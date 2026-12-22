#!/usr/bin/env bash
# Send a Telegram message (HTML format).
#
# Usage: telegram.sh <text>
# Needs TELEGRAM_ID and TELEGRAM_TOKEN environment variables,
# nothing is sent without them. This script never fails.
set -uo pipefail

text="${1:?text is required}"

if [ -z "${TELEGRAM_ID:-}" ] || [ -z "${TELEGRAM_TOKEN:-}" ]; then
  echo "No Telegram settings, message not sent"
  exit 0
fi

# Seconds to wait after each failed try, none after the last one
for wait in 10 30 60 0; do
  # URL is given on standard input to keep the token out of the processes list
  if error=$(printf 'url = "%s/bot%s/sendMessage"\n' "${TELEGRAM_API:-https://api.telegram.org}" "$TELEGRAM_TOKEN" | curl --config - -fsS -o /dev/null --max-time 20 \
    --data-urlencode "chat_id=${TELEGRAM_ID}" \
    --data-urlencode "parse_mode=HTML" \
    --data-urlencode "disable_web_page_preview=true" \
    --data-urlencode "text=${text}" 2>&1); then
    exit 0
  fi
  echo "Telegram message not sent: ${error}"
  sleep "$wait"
done

# Title "Telegram" is searched by workflow telegram-watch.yml of JcDenis/gh2da,
# which opens an issue there with the messages not sent.
message="Message not sent (${error//$'\n'/ })"$'\n'"${text}"
message="${message//'%'/%25}"
echo "::warning title=Telegram::${message//$'\n'/%0A}"
exit 0
