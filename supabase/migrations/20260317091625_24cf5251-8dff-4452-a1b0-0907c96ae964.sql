CREATE POLICY "Anyone can read social settings"
ON public.site_settings
FOR SELECT
TO anon, authenticated
USING (key LIKE 'social_%');