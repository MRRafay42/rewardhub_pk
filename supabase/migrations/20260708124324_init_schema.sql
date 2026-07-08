-- ==========================================
-- USERS
-- ==========================================
create table public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  name text,
  email text unique not null,
  coins integer not null default 0,
  referral_code text unique not null,
  referred_by uuid references public.users(id),
  is_banned boolean not null default false,
  created_at timestamptz not null default now()
);

create index idx_users_referral_code on public.users(referral_code);

-- ==========================================
-- TASKS
-- ==========================================
create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('ad', 'install', 'link')),
  title text not null,
  reward integer not null check (reward > 0),
  url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ==========================================
-- TASK COMPLETIONS (tracks who did what — prevents replay/farming)
-- ==========================================
create table public.task_completions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  task_id uuid not null references public.tasks(id) on delete cascade,
  completed_at timestamptz not null default now(),
  unique (user_id, task_id, completed_at)  -- refined further in fraud-control step
);

create index idx_task_completions_user on public.task_completions(user_id);

-- ==========================================
-- DRAWS
-- ==========================================
create table public.draws (
  id uuid primary key default gen_random_uuid(),
  draw_date date not null unique,
  prize_amount integer not null,
  status text not null default 'open' check (status in ('open', 'closed', 'completed')),
  winner_id uuid references public.users(id),
  created_at timestamptz not null default now()
);

-- ==========================================
-- DRAW ENTRIES (many-to-many: users <-> draws)
-- ==========================================
create table public.draw_entries (
  id uuid primary key default gen_random_uuid(),
  draw_id uuid not null references public.draws(id) on delete cascade,
  user_id uuid not null references public.users(id) on delete cascade,
  entries integer not null default 1 check (entries > 0),
  created_at timestamptz not null default now(),
  unique (draw_id, user_id)
);

create index idx_draw_entries_draw on public.draw_entries(draw_id);

-- ==========================================
-- TRANSACTIONS (coin ledger — source of truth for balance)
-- ==========================================
create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  type text not null check (type in ('earn', 'spend', 'withdraw', 'referral_bonus')),
  amount integer not null,
  reference_id uuid,  -- links to task_completions.id, draw_entries.id, etc.
  created_at timestamptz not null default now()
);

create index idx_transactions_user on public.transactions(user_id);

-- ==========================================
-- WITHDRAWALS
-- ==========================================
create table public.withdrawals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  amount integer not null check (amount > 0),
  method text not null check (method in ('easypaisa', 'jazzcash')),
  account_number text not null,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reviewed_by uuid,
  created_at timestamptz not null default now()
);

create index idx_withdrawals_status on public.withdrawals(status);