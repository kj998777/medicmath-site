-- 메딕수학 홈페이지: 고등부 카드를 겨울방학 반(공통수학·대수·확통+미적분Ⅱ)으로 + 수강 인원 + 겨울방학 시간표 (2026-12-27 이은상 선생님)
--  · 예비고1 → 예비고1 · 공통수학 (4/5)
--  · 고1     → 고1 · 대수 (3/5)
--  · 고2     → 고2 · 확통 + 미적분Ⅱ (2/5), 설명 끝에 "확률과 통계만 수강하는 경우는 상담 후 결정합니다."
--  · 시간표  → 수업 안내 카드 아래에 표시 (코드 기본값과 같은 내용을 DB에도 저장)
-- 여러 번 실행해도 결과가 같다(배지·설명이 이미 바뀌어 있으면 다시 붙이지 않음).
update public.site_content
set data = jsonb_set(jsonb_set(
  data,
  '{programs}',
  (select jsonb_agg(
     case
       when e->>'badge' in ('예비고1', '예비고1 · 공통수학')
         then e || '{"badge":"예비고1 · 공통수학","enrolled":4,"capacity":5}'::jsonb
       when e->>'badge' in ('고1', '고1 · 대수')
         then e || '{"badge":"고1 · 대수","enrolled":3,"capacity":5}'::jsonb
       when e->>'badge' in ('고2', '고2 · 확통 + 미적분Ⅱ')
         then e || jsonb_build_object(
                'badge', '고2 · 확통 + 미적분Ⅱ', 'enrolled', 2, 'capacity', 5,
                'body', case when e->>'body' like '%확률과 통계만 수강하는 경우는 상담 후 결정합니다.%' then e->>'body'
                             else rtrim(rtrim(e->>'body'), '.') || '. 확률과 통계만 수강하는 경우는 상담 후 결정합니다.' end)
       else e
     end order by ord)
   from jsonb_array_elements(data->'programs') with ordinality as t(e, ord))
),
  '{timetable}',
  '{
    "title": "고등부 겨울방학 시간표",
    "note": "1월 둘째 주부터 적용 예정입니다. 한 번 수업은 3시간으로, 수업 2시간 뒤 1시간은 학생이 스스로 문제를 풉니다.",
    "rows": [
      {"name": "공통수학", "days": "월·수·금", "time": "12:00~15:00", "detail": "수업 12:00~14:00 · 문제 풀이 14:00~15:00"},
      {"name": "대수", "days": "월·화·금", "time": "15:30~18:30", "detail": "수업 15:30~17:30 · 문제 풀이 17:30~18:30"},
      {"name": "확률과 통계", "days": "화·목", "time": "13:00~16:00", "detail": "수업 13:00~15:00 · 문제 풀이 15:00~16:00"},
      {"name": "미적분Ⅱ", "days": "목", "time": "15:00~18:00", "detail": "수업 15:00~17:00 · 문제 풀이 17:00~18:00"}
    ]
  }'::jsonb
),
updated_at = now()
where id = 'main';
