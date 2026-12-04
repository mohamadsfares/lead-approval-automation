# Lead Approval Automation

An n8n workflow that takes qualified leads from my [AI Lead Assistant](https://github.com/mohamadsfares/ai-lead-assistant) API, saves them in Supabase, and asks the sales team to approve them in Slack before replying to the customer.

> Cedar Ridge Roofing & Renovation (Columbus, Ohio) is a fictional company used as demo data.

## Why

A qualified lead from the chatbot still needs a human to review it and reply. Doing that by hand is slow, and leads go cold. This automation puts each lead in front of a sales person in Slack with Approve / Reject buttons, then replies to the customer automatically once someone approves.

## Planned workflow

Webhook, then the project 3 API (`/qualify-lead`), then save the lead in Supabase, then a Slack message with Approve / Reject buttons, then handle the click, update Supabase, and reply to the customer.

## Status: in progress

- [x] n8n running on a VPS behind Caddy (HTTPS + login), as a systemd service
- [x] First workflow: manual trigger, then `/qualify-lead`, then If qualified (both branches tested)
- [x] `leads` table design
- [x] Webhook trigger and saving leads to Supabase
- [x] Slack approval message with buttons
- [ ] Handle the click, update Supabase, reply to the customer
- [ ] Error handling, tests, security
- [ ] Diagram and demo video

## Files

| File | What it is |
|---|---|
| `lead_approval_v0.json` | First n8n workflow. Import it in n8n with the `...` menu, then Import from file |
| `sql/leads_table.sql` | The `leads` table for Supabase |
| workflows/lead_intake_v1.json| Lead intake workflow: webhook, then/qualify-lead, then save to Supabase. Import it the same way |

## Stack

n8n, FastAPI (project 3), Claude Haiku 5.5, Supabase Postgres, Slack, Caddy, Ubuntu VPS.
