-- 15 dic 2026 · Días cerrados del club + «Disponible para jugar» en el Tablón.
-- Se puede ejecutar más de una vez sin problema.

-- 1) Días cerrados: nadie puede crear, aceptar ni mover un partido a estos días.
create table if not exists closed_days (
  day    date primary key,
  reason text
);
insert into closed_days (day, reason) values
  ('2026-12-23', 'Club cerrado'),
  ('2026-12-24', 'Nochebuena'),
  ('2026-12-25', 'Navidad'),
  ('2026-12-31', 'Nochevieja'),
  ('2027-01-01', 'Año Nuevo')
on conflict (day) do nothing;
alter table closed_days enable row level security;   -- solo la app (servidor) la lee

-- El trigger lo impide también en la base de datos, aunque alguien salte la app.
-- Los retos ya existentes en esos días no se tocan: solo se bloquea crearlos, aceptarlos o moverlos ahí.
create or replace function block_closed_days() returns trigger language plpgsql as $$
begin
  if tg_table_name = 'challenges' then
    if (tg_op = 'INSERT' or new.play_at is distinct from old.play_at
        or (new.status = 'accepted' and old.status is distinct from 'accepted'))
       and exists (select 1 from closed_days where day = new.play_at::date) then
      raise exception 'CLOSED_DAY: el % el club está cerrado', new.play_at::date using errcode = 'P0001';
    end if;
    if new.post_at is not null and (tg_op = 'INSERT' or new.post_at is distinct from old.post_at)
       and exists (select 1 from closed_days where day = new.post_at::date) then
      raise exception 'CLOSED_DAY: el % el club está cerrado', new.post_at::date using errcode = 'P0001';
    end if;
  else
    if (tg_op = 'INSERT' or new.day is distinct from old.day)
       and exists (select 1 from closed_days where day = new.day) then
      raise exception 'CLOSED_DAY: el % el club está cerrado', new.day using errcode = 'P0001';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists challenges_closed_days on challenges;
create trigger challenges_closed_days before insert or update on challenges
  for each row execute function block_closed_days();

-- 2) Disponible para jugar (una por jugador y día; caduca sola al pasar la hora final)
create table if not exists availability (
  id         bigserial primary key,
  player     uuid not null references players(id) on delete cascade,
  day        date not null,
  from_t     time not null,
  to_t       time not null,
  court      text check (court in ('me','other')),   -- quién reserva pista: yo · el rival
  balls      text check (balls in ('me','other')),   -- quién trae bolas
  note       text check (char_length(note) <= 120),
  taken      boolean not null default false,          -- ya tiene partido ese día
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (to_t > from_t),
  unique (player, day)
);
create index if not exists availability_day on availability (day);
alter table availability enable row level security;   -- solo la app (servidor) la lee y escribe

drop trigger if exists availability_closed_days on availability;
create trigger availability_closed_days before insert or update on availability
  for each row execute function block_closed_days();
