
CREATE TABLE public.lesson_pdfs (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  title text NOT NULL DEFAULT '',
  pdf_url text NOT NULL DEFAULT '',
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);

ALTER TABLE public.lesson_pdfs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins can manage lesson pdfs"
  ON public.lesson_pdfs FOR ALL
  TO authenticated
  USING (has_role(auth.uid(), 'admin'::app_role))
  WITH CHECK (has_role(auth.uid(), 'admin'::app_role));

CREATE POLICY "Anyone can view pdfs of published lessons"
  ON public.lesson_pdfs FOR SELECT
  TO authenticated
  USING (EXISTS (
    SELECT 1 FROM lessons WHERE lessons.id = lesson_pdfs.lesson_id AND lessons.is_published = true
  ));
