# Chat assistant setup

The chat endpoint requires PHP 8 or later with the cURL extension, served from the same
origin as the website. A static-only host cannot run `chat.php`.

## Local development

1. Rotate any API keys that have been pasted into a chat, issue, or repository.
2. Copy `.env.local.example` to `.env.local` in the project root.
3. Add your replacement keys to `.env.local` as `GEMINI_API_KEY=value` and
   `GROQ_API_KEY=value`.
4. Run `.\dev-server.ps1` in PowerShell, then open `http://127.0.0.1:8123/`.

Git ignores `.env.local`. Keep the actual key values out of HTML, JavaScript, source control,
and public build variables.

## Production, if needed later

Set the same environment variables in the PHP host's secret configuration. Never reuse
the local `.env.local` file in a public deployment.

The endpoint tries Groq if Gemini is unavailable. Keep both keys out of HTML, JavaScript,
source control, and public build variables. The chat widget stays available for WhatsApp
handoff if the endpoint or provider is unavailable.
