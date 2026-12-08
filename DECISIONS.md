# Decisions: Lead Approval Automation

## D22: A separate repo for project 4 (1 Dec 2026)
- **Why:** project 3 is the API and stays as it is; project 4 is the automation around it and holds the exported n8n workflow JSON, the Supabase SQL and the docs. Two repos show two separate, reusable pieces.
- **Repo:** `lead-approval-automation`.
- **Rejected:** adding the workflow to the project 3 repo (mixes the service and the automation, and makes the project 3 history harder to read).

## D23: n8n on the laptop for learning, then on the VPS, with Node 24 (1 Dec 2026)
- **Why:** learning nodes and expressions needs no server. Slack buttons need a public HTTPS URL, which the VPS (Caddy + domain) already gives me, and running it myself is the skill the target job asks for.
- **Node 24 LTS**, not 26: one of n8n's dependencies has no prebuilt binary for Node 26 yet.
- **Rejected:** Docker Desktop on Windows (WSL2, high memory use on an 8 GB laptop); n8n cloud (a trial that ends, and no server practice).
- **Risk:** the VPS expires on 19 Dec 2026, so renewal has to be decided before the project depends on it.

## D24: The customer reply is an email to a test inbox I own (1 Dec 2026)
- **Why:** Cedar Ridge is fictional, so there are no real customers to reply to. A test inbox shows the full flow end to end without contacting anyone.
- **Update (5 Dec):** sent with Resend, see D29.

## D25: The `leads` table keeps the original conversation and the approval trail (1 Dec 2026)
- **Why:** the lead fields mirror the project 3 response so n8n maps them one to one; `budget` stays text because the API returns phrases like "around $12,000". `status`, `slack_message_ts`, `decided_by`, `decided_at` and `reply_sent_at` record who approved what and whether the email went out. The raw `conversation` is kept for audit and re-runs.
- **Security:** RLS on with no policies, as in project 3: only the secret key used by n8n can read or write.

## D26: Slack for approvals, with a card and buttons (4 Dec 2026)
- **Why:** sales people already live in Slack, and a card with Approve / Reject buttons needs no new tool. The Slack app has only `chat:write` and `chat:write.public`, so it can post but not read anything else.
- **Rejected:** approval by email link (slower, and no in-place update of the decision).

## D27: Two workflows, not one (5 Dec 2026)
- **Why:** intake and the click are separate events with separate webhooks (`new-lead`, `slack-action`). Splitting them keeps each short and testable. The Slack message carries the lead id in the button `value`, so the second workflow needs no shared state.
- **Rejected:** one workflow with a Wait node (holds an execution open for hours or days).

## D28: Verify every Slack click in a Code node (6 Dec 2026)
- **Why:** the click URL is public, so anyone could post a fake "approve". The Code node checks the HMAC SHA256 signature and rejects requests older than 5 minutes. The signing secret is an environment variable on the server, never in the workflow or repo.
- **Also:** the lead is loaded first and acted on only if still `pending` (double-click protection), and only listed Slack user ids can decide (allow-list).
- **Tested:** a forged request failed with a Slack alert; a second click and a click from a fake user were both ignored.

## D29: Resend for the customer email (5 Dec 2026)
- **Why:** a simple HTTP API call from n8n, free tier, no mailbox password to store.
- **Trade-off:** in free test mode it only delivers to my own inbox, and mails from `onboarding@resend.dev` land in spam. A real setup needs a verified domain.
- **Rejected:** Gmail node (OAuth setup and app-password handling for little gain).

## D30: A shared error alert workflow (6 Dec 2026)
- **Why:** a failed n8n run is silent. One Error Workflow, set on both workflows, posts a warning with the workflow and node name in `#new-leads`.

## D31: The VPS is not renewed, so the project is shown through the repo (2 Dec 2026)
- **Why:** the VPS was only for job applications and expires on 19 Dec 2026. Live links stop then, so the proof is the repo, the README with the diagram, the exported workflows and a short demo video or screenshots.
- **Cleanup before expiry:** delete the Supabase key `n8n_vps` and the Resend key `n8n_vps`.
