# API Key Safety

## Immediate Action
1. Revoke the exposed key in Google Cloud Console.
2. Create a new key.
3. Restrict the new key:
- API restrictions: `YouTube Data API v3` only
- Application restrictions: HTTP referrers or server IPs only

## Local Setup
1. Copy `.env.example` to `.env`
2. Put the new key in `YOUTUBE_API_KEY`
3. Keep `.env` private (already ignored by `.gitignore`)

## Never Do
- Do not paste API keys into HTML files.
- Do not paste API keys into public chats or repos.

