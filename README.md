# Lead Approval Automation

An n8n workflow that takes qualified leads from my [AI Lead Assistant](https://github.com/mohamadsfares/ai-lead-assistant) API, saves them in Supabase, and asks the sales team to approve them in Slack before replying to the customer.

> Cedar Ridge Roofing & Renovation (Columbus, Ohio) is a fictional company used as demo data.

## Why

A qualified lead from the chatbot still needs a human to review it and reply. Doing that by hand is slow, and leads go cold. This automation puts each lead in front of a sales person in Slack with Approve / Reject buttons, then replies to the customer automatically once someone approves.

## How it works

```mermaid
flowchart LR
    W["POST /webhook/new-lead<br/>(conversation)"] --> Q["Project 3 API<br/>/qualify-lead"]
    Q --> DB1[("Supabase<br/>leads table")]
    DB1 --> IF{"Qualified?"}
    IF -- no --> E1["Saved as not_qualified<br/>(nothing posted)"]
    IF -- yes --> S["Slack card<br/>Approve / Reject"]
    S -->|click| H["POST /webhook/slack-action"]
    H --> V["Verify Slack signature"]
    V --> P{"Still pending<br/>and allowed user?"}
    P -- no --> E2["Ignored"]
    P -- yes --> U["Update lead in Supabase<br/>+ update Slack card"]
    U --> A{"Approved?"}
    A -- yes --> M["Email the customer (Resend)"]
    M --> R["Save reply_sent_at"]
    A -- no --> E3["Done: Rejected"]
```

Two n8n workflows do the work, and a third one reports errors:

1. **Lead intake**: webhook, then `/qualify-lead`, then save the lead in the `leads` table. If it is qualified, post a card with Approve / Reject buttons in `#new-leads`. Not-qualified leads are saved but not posted.
2. **Lead decision**: receives the Slack click, checks the signature, loads the lead, ignores the click if the lead is no longer pending or the clicker is not on the allow-list, then updates Supabase, updates the Slack card, and (if approved) emails the customer and records `reply_sent_at`.
3. **Error alert**: set as the Error Workflow of both; posts a warning in `#new-leads` when a node fails.

## Security and reliability

- **Slack signature check:** every click is verified (HMAC SHA256 of `v0:timestamp:body` with the signing secret, rejects requests older than 5 minutes). A forged request fails and triggers an alert.
- **Double-click protection:** the lead is loaded first and only acted on if its status is still `pending`.
- **Allow-list:** only listed Slack user ids can approve or reject.
- **Secrets** live in n8n credentials and a server-side env file, never in the workflows or this repo.
- **Error alerts** in Slack for any failed run.

All of these were tested: a real click, a forged request, a second click, and a click from a non-allowed user.

## Files

| File | What it is |
|---|---|
| `lead_approval_v0.json` | First learning workflow (manual trigger, `/qualify-lead`, If qualified) |
| `sql/leads_table.sql` | The `leads` table for Supabase |
| `workflows/lead_intake_v4.json` | Current Lead intake workflow |
| `workflows/lead_decision_v3.json` | Current Lead decision workflow (signature check, double-click, allow-list, email) |
| `workflows/error_alert_v1.json` | Error alert workflow |
| `workflows/*_v1`, `_v2`, `_v3` | Earlier versions, kept as history |

To try them: in n8n use the `...` menu, then Import from file. Credentials are not included. Replace `YOUR_TEST_INBOX@example.com` and `YOUR_SLACK_USER_ID`, and set `SLACK_SIGNING_SECRET` in the n8n environment.

## Demo

Watch the demo video (about 4 minutes): [Lead Approval Automation with Slack and AI](https://www.loom.com/share/b4f5c547c9de4078a8d7c94a349009a1)

The live n8n instance runs on my own VPS until 19 Jan 2027 and is taken offline after that. The video and the workflow files in this repo show the full flow either way.

## Known limits

- The customer reply is an email sent with Resend in free test mode: it only delivers to my own inbox, and mails from `onboarding@resend.dev` land in spam. A real setup needs a verified domain.
- `/webhook/new-lead` has no secret or signature check (fine for a demo, a real setup needs one).
- Someone who is not on the allow-list gets no feedback; the click is ignored silently.
- The project 3 API has no API key yet; it is only protected by its rate limit.
- Test rows from earlier sessions are still in the `leads` table.

## Status: complete

- [x] n8n running on a VPS behind Caddy (HTTPS + login), as a systemd service
- [x] First workflow: manual trigger, `/qualify-lead`, If qualified
- [x] `leads` table design
- [x] Webhook trigger and saving leads to Supabase
- [x] Slack approval message with buttons
- [x] Handle the click, update Supabase, reply to the customer
- [x] Error handling, tests, security
- [x] Diagram
- [x] Demo video

## Stack

n8n, FastAPI (project 3), Claude Haiku 5.5, Supabase Postgres, Slack, Resend, Caddy, Ubuntu VPS.

