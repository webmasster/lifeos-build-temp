# Free AI for the character assistant — research + chosen design

Date: 2026-12-15 (Asia/Tehran). Scope: a smart Persian brain for the
Personal Life OS character, **free only** (no OpenAI, no paid tier),
**zero setup for the owner** — Jarvis does every configuration step,
nothing is assigned to Mohammadreza, and the app must work complete
with no key at all.

## The honest headline

**A truly unlimited, no-filter, free AI does not exist.** Every free
tier below has a hard cap (requests/day, tokens/day, or compute/day),
content policies, and the right to shrink or retire models — Groq
tightened its free chat cap from 1,000 to **100 requests/day** in
December 2026 (see below), and Hugging Face removed free inference
credits entirely. Anyone promising "unlimited free AI" is either
abusing someone else's keys, scraping a consumer chat product
(against its terms, and it breaks), or lying.

So the design is **offline-first**: a rich hand-written Persian
knowledge/dialogue engine inside the app is the complete product on
its own. Free online models only *enhance* open-ended chat when
Jarvis has provisioned keys and the network/provider cooperate.
Any failure falls back to the offline reply; online success is
never faked (the reply carries its true source, and the sheet
labels online answers «پاسخ آنلاین»).

## Provider comparison (checked 2026-12-15)

Evidence labels: **[read]** = page opened and read in this research;
**[snippet]** = search-result snippet only, not opened — treat the
number as reported, not verified first-hand.

| Provider | Free allowance (current) | Key / card | Iran reachability | Persian quality |
|---|---|---|---|---|
| **Groq** | Chat models (`openai/gpt-oss-120b`, `openai/gpt-oss-20b`, `qwen/qwen3.8-27b`): **10 RPM, 100 RPD**, 8K TPM, 200K TPD, per *organisation* **[read]** | API key from GroqCloud console; payment method only needed to *upgrade* to Developer tier **[read]** | No official Iran statement found; US company, sanctions risk, unproven from an Iranian IP — must be treated as may-not-reach | Qwen3.8-27B reported best Persian score on the Open Persian LLM Leaderboard (76.1) **[snippet]**; GPT-OSS trained mostly on English **[snippet]** |
| **Cloudflare Workers AI** | **10,000 Neurons/day** shared across all models, reset 00:00 UTC; beyond that on Workers Free requests fail (HTTP 429, code 3036) **[read]**; text generation ~300 RPM **[snippet]** | Cloudflare account + API token (Workers AI Read/Edit) + account ID **[snippet]**; Workers Free plan, no card stated **[snippet]** | Eligibility from Iran is an open question in Cloudflare's own community forum with no official confirmation **[snippet]** — unproven | Gemma family reported strong Persian (Gemma 3: 87% factual / 66% cultural on DivanBench) **[snippet]**; `@cf/google/gemma-4-26b-a4b-it` listed on the free allowance **[snippet]** |
| **Google Gemini (AI Studio)** | Free tier exists but small and unpublished per model; reported Flash ≈ 5 RPM / **20 RPD**, Flash-Lite ≈ 15 RPM / 500 RPD, per *project* **[snippet]**; free-tier content may be used to improve Google's products, human review possible **[snippet]** | Google account + AI Studio API key, no card for free tier **[snippet]** | **Iran is not on Google's available-regions list for AI Studio / Gemini API**; requests from Iran get 400 `FAILED_PRECONDITION` / 403 **[snippet]** — disqualifying for our users | Gemini Persian is generally strong, but unreachable = irrelevant |
| **OpenRouter `:free`** | 20 RPM, **50 RPD**; 1,000 RPD only after buying ≥ $10 of credits once **[snippet]** — that purchase violates "no paid", so 50/day is the real number | Account + API key **[snippet]** | No Iran evidence found either way **[snippet]** | Free catalog is small and churns (13 `:free` IDs on 2026-12-15, incl. Gemma 4) **[snippet]** |
| **Hugging Face Inference Providers** | **No free inference credits anymore** (removed autumn 2026); free accounts must buy credits, PRO $9/mo includes $2 **[snippet]** | HF account + token **[snippet]** | — | — (not free; excluded) |

### Groq limit change — why older guides are wrong

Guides written before mid-December 2026 quote 30 RPM / 1,000 RPD
(and 14,400 RPD for the retired `llama-3.1-8b-instant`, shut down
2026-08-16) **[snippet]**. Groq's own rate-limits page, opened
2026-12-15, now lists the free chat models at **10 RPM / 100 RPD /
8K TPM / 200K TPD**, organisation-level, 429 past the cap **[read]**.
One guide had already flagged a reported 2026-12-14 tightening to
exactly 10/100 **[snippet]** — the official page confirms it.
**Design consequence:** the free quota is *shared by every install
using the same key*, so online must be spent sparingly (see routing
below) and can never be the product's backbone.

### Iran reachability — honest status

- Gemini: officially not offered in Iran **[snippet]** → excluded.
- Groq / Cloudflare / OpenRouter: **no proof either way** was found.
  Cloudflare community threads from Iranian developers asking
  exactly this got no official answer **[snippet]**. US sanctions
  law is program-specific; OFAC authorises *certain* cloud services
  incident to internet communications to Iran, not AI services in
  general **[snippet]**. Practical stance: the app must behave
  perfectly when these endpoints are unreachable from Iran (they
  may be geo-blocked, filtered, or fine) — which the offline-first
  design guarantees. A real-phone test on an Iranian IP without VPN
  is still owed before claiming online works in Iran.

## Chosen architecture

1. **Offline brain (primary, complete alone)** —
   `app/lib/features/character/assistant_knowledge.dart` +
   the offline engine in `assistant_brain.dart`:
   scored Persian intent matching (script-normalised: ي/ك/ة, ZWNJ,
   diacritics/ezafe hamza folded), tutorial Q&A for **every** feature
   (voice planning, tasks, habits/garden, focus, health, goals,
   learning, coach, Google sync, premium, character), planning /
   coaching / habits / focus / health / goals / learning guidance,
   motivation, mood support, small talk, honest fallback,
   conversation memory (user name, last topics, «بیشتر بگو» /
   «دوباره بگو» follow-ups), and real app data read-only via the
   existing Riverpod controllers (open tasks, done today, habits
   done/total, best streak, goals — counts only). «تو» form,
   character name/personality throughout.
2. **Groq (online primary)** — `qwen/qwen3.8-27b` (best reported
   Persian of the free chat models), OpenAI-compatible
   `POST https://api.groq.com/openai/v1/chat/completions`.
3. **Cloudflare Workers AI (online fallback)** —
   `@cf/google/gemma-4-26b-a4b-it` via
   `POST https://api.cloudflare.com/client/v4/accounts/{id}/ai/run/{model}`
   (REST shape **[snippet]**; 10k-Neuron cap and 429 behaviour
   **[read]**). At the reported Gemma-4-26B neuron prices
   (9,091 in / 27,273 out per 1M tokens **[snippet]**) a short chat
   turn (~500 in / 300 out) costs ≈13 Neurons → roughly **700+
   turns/day**, far above Groq's 100 — a good fallback.
4. **Routing (quota conservation):** known app answers, status
   (real data), greetings etc. always answer offline instantly and
   spend **zero** online quota. Only open-ended intents (planning,
   coaching, motivation, small talk) and unknown questions try
   Groq → Cloudflare → offline, each with a 12 s timeout, falling
   through on *any* error (no key, 429, timeout, unreachable,
   malformed payload).

Model IDs are overridable (`GROQ_MODEL`, `CF_MODEL` dart-defines)
because free catalogs retire models without much notice — Groq
retired its Llama chat models in 2026 **[snippet]**, Cloudflare
deprecated models on 2026-11-20 **[snippet]**.

## Key handling — honest, owner does nothing

- **No secret in the repo, none in plaintext source.** Keys enter
  only two ways, both done by Jarvis:
  1. Build-time injection: `--dart-define=GROQ_API_KEY=…`
     `--dart-define=CF_ACCOUNT_ID=…` `--dart-define=CF_API_TOKEN=…`
     (read via `String.fromEnvironment` in `AssistantAiConfig`).
  2. Secure-storage provisioning into `flutter_secure_storage`
     keys `assistant_groq_api_key`, `assistant_cf_account_id`,
     `assistant_cf_api_token` (read at startup; build-time wins).
     There is deliberately **no owner-facing key UI**.
- **A key baked into a public APK is extractable** (dart-defines
  are strings in the binary; secure storage only protects at rest
  on that device). For a personal/test build that is an accepted,
  documented risk — worst case someone burns the *free* quota and
  the app falls back offline; no payment method is attached, so
  no bill can occur on Groq Free / Workers Free (requests simply
  fail past the cap **[read]**).
- **For public release, use a proxy**: a tiny Cloudflare Worker
  (free tier) holding the Groq/CF keys server-side, with per-device
  rate limiting, is the recommended route. That is Jarvis's future
  work, not the owner's, and the client already degrades cleanly
  if the proxy is absent.
- **Privacy:** an online request sends the user's message, up to
  8 recent turns, the character name, the user's first name if they
  told it, and *counts only* from app data — never task/habit
  titles. The sheet shows a hint when online is configured
  («سؤال‌های باز برای پاسخ هوشمند آنلاین فرستاده می‌شن…») and labels
  online replies. Gemini was also rejected partly because its free
  tier may train on submitted content **[snippet]**.

## What Jarvis still has to do (owner: nothing)

1. Create the GroqCloud + Cloudflare accounts and free keys
   (no card), inject via dart-define in the build command or
   provision secure storage.
2. Real-phone test from Iran without VPN: does Groq/CF answer?
   Until then, online-in-Iran is **unproven**; offline is the
   guaranteed experience.
3. Before public store release: stand up the key-holding proxy
   and per-device limits; re-check free-tier numbers (they move).

## Knowledge sources for the offline brain

- App facts (features, voice-planning day-lock flow, garden/streak
  rules, Google silent sync, premium prices ۱۴۹٬۰۰۰ / ۹۹۰٬۰۰۰ /
  ۲٬۴۹۰٬۰۰۰ تومان + ۷-day trial, character builder) are taken from
  the app itself: `tutorial_page.dart`, `assistant_avatar.dart`,
  `billing_config.dart`, `habits_controller.dart` and the standing
  product decisions — not invented.
- Coaching guidance is hand-written general practice (tiny first
  step, 1-3-5 day, implementation intentions, spaced repetition,
  Pomodoro) phrased in the garden voice; health answers explicitly
  decline diagnosis and refer serious symptoms to a doctor.
- Provider facts are sourced above with [read]/[snippet] labels.

## Sources

Read in full **[read]**:
- Groq rate limits (official, opened 2026-12-15):
  https://console.groq.com/docs/rate-limits
- Groq billing FAQs (official; payment method only for Developer
  upgrade): https://console.groq.com/docs/billing-faqs
- Cloudflare Workers AI errors (official; 10,000 Neurons/day,
  429/3036 past cap): https://developers.cloudflare.com/workers-ai/platform/errors

Search snippets only **[snippet]** (not opened):
- Groq free-tier history/model retirements:
  https://blog.laozhang.ai/en/posts/groq-api-free-tier ·
  https://aiforgeguide.com/groq-api-free-tier/ ·
  https://www.grizzlypeaksoftware.com/articles/p/groq-free-tier-in-2027-whats-left-after-a-year-of-cuts-veoij16h
- Cloudflare Neurons/pricing/REST shape:
  https://luciqa.com/blog/cloudflare-workers-ai-free-tier-neurons/ ·
  https://developers.cloudflare.com/workers-ai/get-started/rest-api/?cf_page=workers-ai-streaming%2F ·
  https://www.aiblogly.com/how-to-get-cloudflare-workers-ai-api-key-for-free
- Cloudflare Iran eligibility unanswered:
  https://community.cloudflare.com/t/is-cloudflare-workers-ai-free-available-to-users-in-iran/983893 ·
  https://community.cloudflare.com/t/title-can-a-business-operating-from-iran-use-cloudflare-workers-ai/984042
- Gemini free limits / data use / Iran not offered:
  https://www.aifreeapi.com/en/posts/google-gemini-api-free-tier ·
  https://www.su8.codes/blog/google-ai-studio-free-vs-paid-api ·
  https://luciqa.com/blog/gemini-api-user-location-not-supported/ ·
  https://vpnalert.com/tools/censorship-monitor/gemini/
- OpenRouter free limits:
  https://luciqa.com/blog/openrouter-free-models-limits-credits/ ·
  https://deftrouter.com/blog/openrouter-free-models
- Hugging Face free credits removed:
  https://klymentiev.com/blog/huggingface-inference-api ·
  https://enrai.web.id/blog/huggingface-inference-api-2026
- Persian quality:
  https://zharf.ai/en/services/ai-infrastructure/local-ai-models ·
  https://Hussain-Nazary.github.io/persian-ai-2026-local-models.html ·
  https://aijournalnow.com/qwen3-235b-a22b-vs-gpt-oss-120b/
- Sanctions context:
  https://ofac.treasury.gov/faqs/added/2022-09-23 ·
  https://www.legal500.com/intelligence/united-states/international-law/artificial-intelligence-and-ofac-sanctions-emerging-legal-risks-for-us-companies
