
-- Create storage bucket for lesson PDFs
INSERT INTO storage.buckets (id, name, public) VALUES ('lesson-pdfs', 'lesson-pdfs', true);

-- Allow admins to upload/manage PDFs
CREATE POLICY "Admins can upload lesson pdfs"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'lesson-pdfs' AND public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Admins can update lesson pdfs"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'lesson-pdfs' AND public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Admins can delete lesson pdfs"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'lesson-pdfs' AND public.has_role(auth.uid(), 'admin'));

-- Anyone can view lesson PDFs
CREATE POLICY "Anyone can view lesson pdfs"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'lesson-pdfs');
