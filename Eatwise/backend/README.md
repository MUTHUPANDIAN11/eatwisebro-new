# EatWisely Node.js Backend

Backend API for the **EatWisely Bro** Ayurvedic food wisdom app. Provides AI-powered food analysis, Viruddha Ahara compatibility checks, and daily nutrition guidance.

## Endpoints

| Method | Path                 | Auth | Description                              |
| ------ | -------------------- | ---- | ---------------------------------------- |
| GET    | `/`                  | No   | Root status & docs link                  |
| GET    | `/health`            | No   | Health check, version, configured APIs   |
| GET    | `/food_fact`         | Yes  | AI-generated food / Ayurveda fact        |
| POST   | `/analyze`           | Yes  | Food product analysis                    |
| POST   | `/compare`           | Yes  | Viruddha Ahara food compatibility check  |
| GET    | `/daily_nutrition_ai`| Yes  | Daily nutrition & dosha balancing tips    |
| GET    | `/get_user_scans`    | Yes  | User scan history                        |
| GET    | `/get_highest_scores`| Yes  | Highest scoring products                 |

**Auth** = Firebase ID token as `Authorization: Bearer <token>`.

## Swagger UI

Interactive docs at **`/api-docs`**. Click **Authorize** and paste your Firebase ID token to test protected endpoints.

## Local Development

```bash
# 1. Install dependencies
npm install

# 2. Copy env and fill values
cp .env.example .env

# 3. Start dev server (auto-reload)
npm run dev

# 4. Open Swagger UI
#    http://localhost:3000/api-docs
```

## Environment Variables

| Variable              | Required | Default  | Description                                     |
| --------------------- | -------- | -------- | ----------------------------------------------- |
| `FIREBASE_PROJECT_ID` | Yes      | —        | Firebase project ID for JWT verification         |
| `GROQ_API_KEY`        | Yes*     | —        | Groq API key (default LLM provider)              |
| `GEMINI_API_KEY`      | Yes*     | —        | Google Gemini API key (fallback)                 |
| `OPENAI_API_KEY`      | No       | —        | OpenAI API key (optional fallback)               |
| `LLM_PREFER`          | No       | `auto`   | Preferred LLM: `groq`, `gemini`, `openai`, `auto` |
| `LLM_MOCK`            | No       | `0`      | Set `1` to skip real LLM calls (mock responses)  |
| `PORT`                | No       | `3000`   | Server port                                      |
| `NODE_ENV`            | No       | `development` | `production` enables stricter security       |
| `ALLOWED_ORIGINS`     | No       | `*`      | Comma-separated CORS origins                     |
| `SWAGGER_SERVER_URL`  | No       | —        | Override Swagger "Try it" base URL               |

\* At least one LLM key (Groq or Gemini) is needed for AI features.

## Security

- **Helmet** — sets secure HTTP headers (HSTS, CSP, X-Frame-Options, etc.)
- **Rate limiting** — 100 req/min global, 30 req/min on auth endpoints
- **CORS** — configurable via `ALLOWED_ORIGINS`
- **Firebase Auth** — ID token verification on all protected routes
- **Input sanitization** — request body strings trimmed and length-capped

## Deploy to Render

1. Push this repo to GitHub.
2. Go to [render.com](https://render.com) → **New** → **Web Service**.
3. Connect your GitHub repo and select the `node_backend` folder as the **Root Directory**.
4. Render will auto-detect settings from `render.yaml`. Verify:
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
5. In the Render dashboard **Environment** tab, add the secret env vars:
   - `FIREBASE_PROJECT_ID`
   - `GROQ_API_KEY`
   - `GEMINI_API_KEY`
   - `OPENAI_API_KEY` (optional)
6. Deploy. Your API will be live at `https://eatwiselybro-backend.onrender.com`.

> **Tip:** The free plan spins down after 15 min of inactivity. First request after sleep takes ~30 s.

## Project Structure

```
node_backend/
├── src/
│   ├── server.js          # Entry point — starts Express
│   ├── app.js             # Express app setup (helmet, CORS, rate limit, Swagger)
│   ├── routes.js          # All route handlers
│   ├── swagger.js         # OpenAPI 3.0.3 spec
│   ├── middleware/
│   │   ├── auth.js        # Firebase ID token verification
│   │   └── rateLimiter.js # Rate limit configs
│   └── services/
│       ├── llm.js         # Multi-provider LLM client (Groq → Gemini → OpenAI)
│       ├── facts.js       # Fallback food facts
│       └── viruddha.js    # Ayurvedic compatibility rules
├── render.yaml            # Render deployment blueprint
├── .env.example           # Environment variable template
└── package.json
```
