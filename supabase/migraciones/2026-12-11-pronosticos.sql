-- Ranking ATC · Pronósticos: cada jugador elige quién gana los partidos de los demás
-- Ejecutar en Supabase (SQL Editor) ANTES de subir. Se puede ejecutar varias veces. No borra nada.
create table if not exists predictions (
  challenge_id bigint not null references challenges(id) on delete cascade,
  player       uuid   not null references players(id) on delete cascade,
  pick         uuid   not null references players(id) on delete cascade,
  created_at   timestamptz not null default now(),
  primary key (challenge_id, player)
);
create index if not exists predictions_player on predictions (player);
alter table predictions enable row level security;
