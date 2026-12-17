-- 17 dic 2026 · Retos con varias horas para elegir + «partido abierto» en la disponibilidad.
-- Solo añade columnas; se puede ejecutar más de una vez.
alter table challenges   add column if not exists alt_at timestamp[];                 -- otras horas propuestas (además de play_at)
alter table availability add column if not exists open   boolean not null default false; -- el primero que se apunte, juega
