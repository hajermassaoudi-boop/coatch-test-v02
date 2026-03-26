
-- Fix overly permissive INSERT policies
DROP POLICY "Service can insert purchases" ON public.purchases;
DROP POLICY "Service can insert payments" ON public.payments;

-- Purchases: only authenticated users or admin
CREATE POLICY "Authenticated can insert own purchases" ON public.purchases 
  FOR INSERT WITH CHECK (auth.uid() = student_id OR public.has_role(auth.uid(), 'admin'));

-- Payments: only authenticated users or admin  
CREATE POLICY "Authenticated can insert own payments" ON public.payments 
  FOR INSERT WITH CHECK (auth.uid() = student_id OR public.has_role(auth.uid(), 'admin'));
