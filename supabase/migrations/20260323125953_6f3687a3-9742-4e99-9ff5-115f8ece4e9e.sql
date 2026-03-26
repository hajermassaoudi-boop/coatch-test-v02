
INSERT INTO storage.buckets (id, name, public) VALUES ('branding', 'branding', true);

CREATE POLICY "Anyone can view branding files"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'branding');

CREATE POLICY "Admins can manage branding files"
ON storage.objects FOR ALL
TO authenticated
USING (bucket_id = 'branding' AND public.has_role(auth.uid(), 'admin'))
WITH CHECK (bucket_id = 'branding' AND public.has_role(auth.uid(), 'admin'));

-- Allow public read of branding site_settings
CREATE POLICY "Anyone can read branding settings"
ON public.site_settings FOR SELECT
TO anon, authenticated
USING (key LIKE 'branding_%');
