-- 메딕수학 홈페이지: 고등부는 주 2회·회당 5시간(방학 중 주 3회·회당 3시간) — '고등보습 주 5회' 줄 빼기 (2026-12-19 이은상 선생님)
update public.site_content
set data = jsonb_set(jsonb_set(jsonb_set(
  data,
  '{tuition,rows}',
  (select coalesce(jsonb_agg(e order by ord), '[]'::jsonb)
   from jsonb_array_elements(data->'tuition'->'rows') with ordinality as t(e, ord)
   where not (e->>'subject' like '고등%' and replace(e->>'schedule', ' ', '') = '주5회'))
),
  '{programs}',
  (select jsonb_agg(
     case when e->>'badge' like '%고%' and e->>'badge' not like '중%'
          then e || '{"schedule":"주 2회 · 회당 5시간 (방학 중 주 3회 · 회당 3시간)","point":"주 2회 · 5시간씩"}'::jsonb
          else e end order by ord)
   from jsonb_array_elements(data->'programs') with ordinality as t(e, ord))
),
  '{faqs}',
  (select jsonb_agg(
     case when e->>'q' = '고등부 수업 시간은 어떻게 되나요?'
          then e || jsonb_build_object('a', replace(e->>'a', '고등부는 토·일 주말에 회당 5시간씩 수업합니다.', '고등부는 주 2회, 회당 5시간씩 수업합니다. 방학 중에는 주 3회, 회당 3시간으로 진행합니다.'))
          else e end order by ord)
   from jsonb_array_elements(data->'faqs') with ordinality as t(e, ord))
),
updated_at = now()
where id = 'main';
