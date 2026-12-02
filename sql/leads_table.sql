-- Project 4: Lead Approval Automation
-- Run this in the Supabase SQL editor.
-- Fields mirror what project 3's /qualify-lead returns, plus approval tracking.

create table if not exists public.leads (
  id               uuid primary key default gen_random_uuid(),
  created_at       timestamptz not null default now(),

  -- from /qualify-lead -> lead
  name             text,
  phone            text,
  email            text,
  town             text,
  budget           text,          -- free text from the API, e.g. 'around $12,000'
  service          text,          -- e.g. 'roof_replacement'
  urgency          text,          -- e.g. 'soon', 'emergency'
  summary          text,

  -- from /qualify-lead -> top level
  qualified        boolean not null,
  reasons          text[] not null default '{}',   -- e.g. {'outside service area'}

  -- the original chat, kept for audit and re-runs
  conversation     text not null,

  -- approval flow
  status           text not null default 'pending'
                   check (status in ('pending', 'approved', 'rejected', 'not_qualified')),
  slack_message_ts text,          -- lets us update the Slack message after a click
  decided_by       text,          -- Slack user who clicked
  decided_at       timestamptz,
  reply_sent_at    timestamptz    -- set after the customer email goes out
);

-- RLS on, no policies: only the service/secret key (used by n8n) can read or write.
alter table public.leads enable row level security;

create index if not exists leads_status_idx on public.leads (status, created_at desc);
