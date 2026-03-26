
-- Add cover_image_url column to lessons
ALTER TABLE public.lessons ADD COLUMN cover_image_url text DEFAULT NULL;

-- Create storage bucket for lesson covers
INSERT INTO storage.buckets (id, name, public) VALUES ('lesson-covers', 'lesson-covers', true);

-- Allow admins to upload/update/delete lesson cover images
CREATE POLICY "Admins can manage lesson covers"
ON storage.objects FOR ALL
TO authenticated
USING (bucket_id = 'lesson-covers' AND public.has_role(auth.uid(), 'admin'))
WITH CHECK (bucket_id = 'lesson-covers' AND public.has_role(auth.uid(), 'admin'));

-- Allow public to view lesson cover images
CREATE POLICY "Anyone can view lesson covers"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'lesson-covers');
