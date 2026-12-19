-- 메딕수학 홈페이지: 교습비 게시표의 중등보습 '주 5회' → '주 3회' (2026-12-19 이은상 선생님)
update public.site_content
set data = jsonb_set(data, '{tuition,rows}',
  (select jsonb_agg(case when e->>'subject' like '중등%' and replace(e->>'schedule', ' ', '') = '주5회'
                         then e || '{"schedule":"주 3회"}'::jsonb else e end order by ord)
   from jsonb_array_elements(data->'tuition'->'rows') with ordinality as t(e, ord))),
    updated_at = now()
where id = 'main';
