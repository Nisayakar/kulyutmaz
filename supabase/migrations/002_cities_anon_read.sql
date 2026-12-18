-- Kayıt ekranındaki şehir listesi için: giriş yapmamış kullanıcı şehirleri okuyabilir.
create policy "cities_select_anon" on public.cities for select to anon using (true);
