-- MY LIFE TRACKER · MIGRAZIONE FINALE 1.0
-- Eseguire UNA VOLTA nel Supabase SQL Editor del progetto esistente.
-- La migrazione è additiva: non elimina né riscrive dati esistenti.

begin;

-- Campi aggiuntivi per transazioni, DDD, misure e viaggi.
alter table public.transactions add column if not exists receipt_path text;
alter table public.business_orders add column if not exists category text;
alter table public.business_orders add column if not exists order_status text not null default 'placed';
alter table public.business_orders drop constraint if exists business_orders_order_status_check;
alter table public.business_orders add constraint business_orders_order_status_check check (order_status in ('placed','processing','shipped','delivered','cancelled'));
alter table public.body_measurements add column if not exists other_measurements jsonb not null default '{}'::jsonb;
alter table public.trips add column if not exists country text;
alter table public.trips add column if not exists companions text;
alter table public.trips add column if not exists transport_mode text;
alter table public.trips add column if not exists distance_km numeric(9,2) check (distance_km is null or distance_km >= 0);
alter table public.trips add column if not exists route_stops text;
alter table public.trip_bookings add column if not exists flight_number text;
alter table public.trip_bookings add column if not exists start_at timestamptz;
alter table public.trip_bookings add column if not exists end_at timestamptz;
alter table public.trip_bookings add column if not exists departure_airport text;
alter table public.trip_bookings add column if not exists arrival_airport text;
alter table public.trip_bookings add column if not exists confirmation_code text;

-- Budget per categoria e mese.
create table if not exists public.monthly_budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null,
  limit_amount numeric(12,2) not null check (limit_amount > 0),
  budget_month date not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint monthly_budgets_unique unique (user_id, category, budget_month),
  constraint monthly_budgets_category_not_blank check (length(trim(category)) > 0)
);

-- Promemoria e notifiche personali.
create table if not exists public.user_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  area text not null default 'general' check (area in ('general','bank','body','travel','uni','ddd')),
  remind_at timestamptz not null,
  is_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_reminders_title_not_blank check (length(trim(title)) > 0)
);

create index if not exists monthly_budgets_user_month_idx on public.monthly_budgets(user_id, budget_month desc);
create index if not exists user_reminders_user_date_idx on public.user_reminders(user_id, remind_at asc);

-- Aggiornamento automatico updated_at.
drop trigger if exists monthly_budgets_set_updated_at on public.monthly_budgets;
create trigger monthly_budgets_set_updated_at before update on public.monthly_budgets
for each row execute function public.set_updated_at();
drop trigger if exists user_reminders_set_updated_at on public.user_reminders;
create trigger user_reminders_set_updated_at before update on public.user_reminders
for each row execute function public.set_updated_at();

-- RLS: ogni utente vede e modifica esclusivamente i propri record.
alter table public.monthly_budgets enable row level security;
alter table public.user_reminders enable row level security;
drop policy if exists monthly_budgets_owner_all on public.monthly_budgets;
create policy monthly_budgets_owner_all on public.monthly_budgets
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists user_reminders_owner_all on public.user_reminders;
create policy user_reminders_owner_all on public.user_reminders
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select, insert, update, delete on public.monthly_budgets, public.user_reminders to authenticated;

commit;

-- Nota: l'archivio file usa il bucket privato mlt-private già configurato nel progetto.
-- Le copie JSON/CSV/XLSX vengono scaricate sul dispositivo; i backup gestiti lato cloud
-- dipendono dal piano e dalle impostazioni di backup del progetto Supabase.
