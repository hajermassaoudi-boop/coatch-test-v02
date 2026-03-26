INSERT INTO public.site_settings (key, value) VALUES
  ('social_twitter', ''),
  ('social_instagram', ''),
  ('social_facebook', ''),
  ('social_youtube', ''),
  ('social_tiktok', '')
ON CONFLICT DO NOTHING;