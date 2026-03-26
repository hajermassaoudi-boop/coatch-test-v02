CREATE POLICY "Anyone can read legal settings"
ON public.site_settings
FOR SELECT
TO anon, authenticated
USING (key LIKE 'legal_%');