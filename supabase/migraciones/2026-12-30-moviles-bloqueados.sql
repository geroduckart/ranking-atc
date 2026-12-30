-- 30 dic 2026 · Móviles bloqueados: no se puede crear una cuenta (ni cambiar el móvil) con estos números.
-- Se puede ejecutar más de una vez sin problema.
create table if not exists blocked_phones (
  phone      text primary key,          -- en formato waPhone (+34600000000)
  reason     text,
  created_at timestamptz not null default now()
);
alter table blocked_phones enable row level security;
