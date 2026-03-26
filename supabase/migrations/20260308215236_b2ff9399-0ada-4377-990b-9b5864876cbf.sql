
-- Table to track which steps a student has completed per lesson
CREATE TABLE public.lesson_step_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL,
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  step_index integer NOT NULL,
  completed_at timestamp with time zone NOT NULL DEFAULT now(),
  UNIQUE (student_id, lesson_id, step_index)
);

ALTER TABLE public.lesson_step_progress ENABLE ROW LEVEL SECURITY;

-- Students can view their own progress
CREATE POLICY "Students can view own step progress"
ON public.lesson_step_progress FOR SELECT
TO authenticated
USING (auth.uid() = student_id);

-- Students can insert their own progress
CREATE POLICY "Students can insert own step progress"
ON public.lesson_step_progress FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = student_id);

-- Admins can view all
CREATE POLICY "Admins can view all step progress"
ON public.lesson_step_progress FOR SELECT
TO authenticated
USING (public.has_role(auth.uid(), 'admin'));

-- Allow update on purchases so we can auto-complete
CREATE POLICY "Students can update own purchases"
ON public.purchases FOR UPDATE
TO authenticated
USING (auth.uid() = student_id)
WITH CHECK (auth.uid() = student_id);
