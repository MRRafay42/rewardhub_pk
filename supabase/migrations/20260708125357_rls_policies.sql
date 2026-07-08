alter table public.users enable row level security;
alter table public.tasks enable row level security;
alter table public.task_completions enable row level security;
alter table public.draws enable row level security;
alter table public.draw_entries enable row level security;
alter table public.transactions enable row level security;
alter table public.withdrawals enable row level security;

-- USERS: users can read/update only their own row
create policy "users_select_own" on public.users
  for select using (auth.uid() = id);

create policy "users_update_own" on public.users
  for update using (auth.uid() = id);

-- TASKS: anyone authenticated can view active tasks
create policy "tasks_select_active" on public.tasks
  for select using (active = true);

-- TASK_COMPLETIONS: users see only their own
create policy "task_completions_select_own" on public.task_completions
  for select using (auth.uid() = user_id);

-- DRAWS: everyone can see open/completed draws
create policy "draws_select_all" on public.draws
  for select using (true);

-- DRAW_ENTRIES: users see only their own entries
create policy "draw_entries_select_own" on public.draw_entries
  for select using (auth.uid() = user_id);

-- TRANSACTIONS: users see only their own
create policy "transactions_select_own" on public.transactions
  for select using (auth.uid() = user_id);

-- WITHDRAWALS: users see/create only their own
create policy "withdrawals_select_own" on public.withdrawals
  for select using (auth.uid() = user_id);

create policy "withdrawals_insert_own" on public.withdrawals
  for insert with check (auth.uid() = user_id);