#!/usr/bin/env bash
set -euo pipefail

TEMPLATE_FILE="${1:-email-template.html}"
CHANNEL_ID="${YOUTUBE_CHANNEL_ID:-UC1qFfHXbdgzy188ILJFw68Q}"
FEED_URL="https://www.youtube.com/feeds/videos.xml?channel_id=${CHANNEL_ID}"

if [[ ! -f "$TEMPLATE_FILE" ]]; then
  echo "Template not found: $TEMPLATE_FILE" >&2
  exit 1
fi

xml_payload="$(curl -fsSL "$FEED_URL")"

xpath_entry_base="/*[local-name()='feed']/*[local-name()='entry'][*[local-name()='link'][contains(@href,'watch?v=')]][1]"
video_url="$(printf '%s' "$xml_payload" | xmllint --xpath "string(${xpath_entry_base}/*[local-name()='link'][@rel='alternate']/@href)" -)"
video_title="$(printf '%s' "$xml_payload" | xmllint --xpath "string(${xpath_entry_base}/*[local-name()='title'])" -)"
published_iso="$(printf '%s' "$xml_payload" | xmllint --xpath "string(${xpath_entry_base}/*[local-name()='published'])" -)"

if [[ -z "$video_url" ]]; then
  echo "Could not find a latest standard video (watch URL) from feed." >&2
  exit 1
fi

video_id="${video_url##*=}"
thumbnail_url="https://img.youtube.com/vi/${video_id}/hqdefault.jpg"

published_no_colon="$(printf '%s' "$published_iso" | sed -E 's/([+-][0-9]{2}):([0-9]{2})$/\1\2/')"
published_human="$(date -j -f "%Y-%m-%dT%H:%M:%S%z" "$published_no_colon" "+%B %-d, %Y")"

safe_url="$(printf '%s' "$video_url" | sed 's/[&/\]/\\&/g')"
safe_thumb="$(printf '%s' "$thumbnail_url" | sed 's/[&/\]/\\&/g')"
safe_title="$(printf '%s' "$video_title" | sed 's/[&/\]/\\&/g')"
safe_date="Uploaded on ${published_human}"
safe_date_escaped="$(printf '%s' "$safe_date" | sed 's/[&/\]/\\&/g')"

perl -0777 -i -pe "
  s#(<a id=\"latest-video-button\"[^>]*href=\")[^\"]+(\"[^>]*>)#\$1${safe_url}\$2#g;
  s#(<a id=\"latest-video-link-image\"[^>]*href=\")[^\"]+(\"[^>]*>)#\$1${safe_url}\$2#g;
  s#(<a id=\"latest-video-link-title\"[^>]*href=\")[^\"]+(\"[^>]*>)#\$1${safe_url}\$2#g;
  s#(<img id=\"latest-video-thumb\"[^>]*src=\")[^\"]+(\"[^>]*>)#\$1${safe_thumb}\$2#g;
  s#(<span id=\"latest-video-title\"[^>]*>)[^<]*(</span>)#\$1${safe_title}\$2#g;
  s#(<td id=\"latest-video-date\"[^>]*>\\s*)[^<]*(\\s*</td>)#\$1${safe_date_escaped}\$2#g;
" "$TEMPLATE_FILE"

echo "Updated latest video:"
echo "  URL:   $video_url"
echo "  Title: $video_title"
echo "  Date:  $safe_date"
