
CREATE TABLE public.lesson_videos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  title text NOT NULL DEFAULT '',
  video_url text NOT NULL DEFAULT '',
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);

ALTER TABLE public.lesson_videos ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins can manage lesson videos"
ON public.lesson_videos FOR ALL
TO authenticated
USING (public.has_role(auth.uid(), 'admin'))
WITH CHECK (public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Anyone can view videos of published lessons"
ON public.lesson_videos FOR SELECT
TO public
USING (EXISTS (
  SELECT 1 FROM public.lessons WHERE lessons.id = lesson_videos.lesson_id AND lessons.is_published = true
));
