-- Ranking ATC · Quién cancela los partidos (para «Cancela a menudo» en el perfil)
-- Ejecutar en Supabase (SQL Editor) ANTES de subir. Se puede ejecutar varias veces. No borra nada.
alter table challenges add column if not exists cancelled_by uuid references players(id) on delete set null;
create index if not exists challenges_cancelled_by on challenges (cancelled_by);

-- Rellena las cancelaciones que ya han pasado, a partir de los avisos del chat del partido
update challenges c set cancelled_by = c.responded_by
where c.cancelled_by is null and c.responded_by is not null
  and exists (select 1 from chat h where h.challenge_id = c.id and h.sender is null
              and (h.body like '% ha cancelado el partido.' or h.body like '% ha cancelado con menos de %'));

-- Comprobación: quién ha cancelado y cuántos
select p.full_name, count(*) as cancelados
from challenges c join players p on p.id = c.cancelled_by
group by p.full_name order by cancelados desc;
