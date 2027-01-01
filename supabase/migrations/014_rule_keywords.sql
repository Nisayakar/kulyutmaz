-- Külyutmaz – Kural seti ek anahtar kelimeleri (1 Ocak 2027)
-- Linksiz sosyal mühendislik mesajları için ("T.C. numaranı at, hesabına para atayım").
-- Supabase SQL Editor'de çalıştırılır. Tekrar çalıştırılırsa aynı kelimeyi ikinci kez eklemez.
-- Her güncelleme, detection_rules tetikleyicisiyle kural seti sürümünü bir artırır.

update public.detection_rules
set parameters = jsonb_set(
  parameters, '{keywords}',
  (parameters->'keywords') || coalesce(
    (select jsonb_agg(k)
     from unnest(array['tc kimlik', 'tc no', 't.c', 't. c', 'kimlik no', 'kimlik numara', 'hesabına']) as k
     where not (parameters->'keywords') ? k),
    '[]'::jsonb))
where code = 'payment_or_info_request';

update public.detection_rules
set parameters = jsonb_set(
  parameters, '{keywords}',
  (parameters->'keywords') || coalesce(
    (select jsonb_agg(k)
     from unnest(array['para at', 'para gönder']) as k
     where not (parameters->'keywords') ? k),
    '[]'::jsonb))
where code = 'prize_bait';
