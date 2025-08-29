-- Location: supabase/migrations/20241229140000_appointment_booking_with_auth.sql
-- Schema: Complete appointment booking system with authentication
-- Integration Type: Full schema creation with auth, providers, services, and appointments
-- Dependencies: auth.users (Supabase built-in)

-- 1. Types and Enums
CREATE TYPE public.user_role AS ENUM ('admin', 'customer', 'provider');
CREATE TYPE public.appointment_status AS ENUM ('pending', 'confirmed', 'completed', 'cancelled', 'no_show');
CREATE TYPE public.day_of_week AS ENUM ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday');

-- 2. Core Tables

-- User profiles table (critical intermediary)
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    phone_number TEXT,
    date_of_birth DATE,
    role public.user_role DEFAULT 'customer'::public.user_role,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Service providers table
CREATE TABLE public.service_providers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    business_name TEXT,
    description TEXT,
    address TEXT,
    phone_number TEXT,
    email TEXT,
    is_active BOOLEAN DEFAULT true,
    rating DECIMAL(2,1) DEFAULT 0.0,
    total_reviews INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Services table
CREATE TABLE public.services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id UUID REFERENCES public.service_providers(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    duration_minutes INTEGER NOT NULL DEFAULT 60,
    price DECIMAL(10,2),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Provider working hours table
CREATE TABLE public.provider_working_hours (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id UUID REFERENCES public.service_providers(id) ON DELETE CASCADE,
    day_of_week public.day_of_week NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_working BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Available slots table
CREATE TABLE public.available_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id UUID REFERENCES public.service_providers(id) ON DELETE CASCADE,
    slot_datetime TIMESTAMPTZ NOT NULL,
    duration_minutes INTEGER NOT NULL DEFAULT 60,
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Appointments table
CREATE TABLE public.appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    service_id UUID REFERENCES public.services(id) ON DELETE CASCADE,
    provider_id UUID REFERENCES public.service_providers(id) ON DELETE CASCADE,
    appointment_datetime TIMESTAMPTZ NOT NULL,
    status public.appointment_status DEFAULT 'pending'::public.appointment_status,
    notes TEXT,
    total_amount DECIMAL(10,2),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Reviews table
CREATE TABLE public.reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    appointment_id UUID REFERENCES public.appointments(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    provider_id UUID REFERENCES public.service_providers(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Essential Indexes
CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_service_providers_user_id ON public.service_providers(user_id);
CREATE INDEX idx_service_providers_is_active ON public.service_providers(is_active);
CREATE INDEX idx_services_provider_id ON public.services(provider_id);
CREATE INDEX idx_services_is_active ON public.services(is_active);
CREATE INDEX idx_provider_working_hours_provider_id ON public.provider_working_hours(provider_id);
CREATE INDEX idx_available_slots_provider_id ON public.available_slots(provider_id);
CREATE INDEX idx_available_slots_datetime ON public.available_slots(slot_datetime);
CREATE INDEX idx_available_slots_is_available ON public.available_slots(is_available);
CREATE INDEX idx_appointments_user_id ON public.appointments(user_id);
CREATE INDEX idx_appointments_provider_id ON public.appointments(provider_id);
CREATE INDEX idx_appointments_service_id ON public.appointments(service_id);
CREATE INDEX idx_appointments_datetime ON public.appointments(appointment_datetime);
CREATE INDEX idx_appointments_status ON public.appointments(status);
CREATE INDEX idx_reviews_appointment_id ON public.reviews(appointment_id);
CREATE INDEX idx_reviews_provider_id ON public.reviews(provider_id);

-- 4. Unique Constraints
CREATE UNIQUE INDEX idx_provider_working_hours_unique ON public.provider_working_hours(provider_id, day_of_week);
CREATE UNIQUE INDEX idx_available_slots_unique ON public.available_slots(provider_id, slot_datetime);
CREATE UNIQUE INDEX idx_reviews_unique ON public.reviews(appointment_id, user_id);

-- 5. Functions (MUST BE BEFORE RLS POLICIES)

-- Function for automatic profile creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_profiles (id, email, full_name, role)
    VALUES (
        NEW.id, 
        NEW.email, 
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        COALESCE((NEW.raw_user_meta_data->>'role')::public.user_role, 'customer'::public.user_role)
    );
    RETURN NEW;
END;
$$;

-- Function to update provider rating
CREATE OR REPLACE FUNCTION public.update_provider_rating()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE public.service_providers
    SET 
        rating = (
            SELECT AVG(rating)::DECIMAL(2,1)
            FROM public.reviews
            WHERE provider_id = NEW.provider_id
        ),
        total_reviews = (
            SELECT COUNT(*)
            FROM public.reviews
            WHERE provider_id = NEW.provider_id
        ),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.provider_id;
    
    RETURN NEW;
END;
$$;

-- Function to mark slot as unavailable when appointment is booked
CREATE OR REPLACE FUNCTION public.handle_appointment_booking()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Mark the slot as unavailable
    UPDATE public.available_slots
    SET is_available = false
    WHERE provider_id = NEW.provider_id
    AND slot_datetime = NEW.appointment_datetime;
    
    RETURN NEW;
END;
$$;

-- 6. Enable RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provider_working_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.available_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- 7. RLS Policies

-- Pattern 1: Core user table - simple policies only
CREATE POLICY "users_manage_own_user_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Pattern 2: Simple user ownership for service providers
CREATE POLICY "users_manage_own_service_providers"
ON public.service_providers
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 4: Public read, private write for services
CREATE POLICY "public_can_read_services"
ON public.services
FOR SELECT
TO public
USING (is_active = true);

CREATE POLICY "providers_manage_own_services"
ON public.services
FOR ALL
TO authenticated
USING (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
)
WITH CHECK (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
);

-- Pattern 2: Provider working hours
CREATE POLICY "providers_manage_own_working_hours"
ON public.provider_working_hours
FOR ALL
TO authenticated
USING (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
)
WITH CHECK (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
);

-- Pattern 4: Public read for available slots
CREATE POLICY "public_can_read_available_slots"
ON public.available_slots
FOR SELECT
TO public
USING (is_available = true);

CREATE POLICY "providers_manage_own_available_slots"
ON public.available_slots
FOR ALL
TO authenticated
USING (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
)
WITH CHECK (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
);

-- Pattern 2: Simple user ownership for appointments
CREATE POLICY "users_manage_own_appointments"
ON public.appointments
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Allow providers to view their appointments
CREATE POLICY "providers_view_their_appointments"
ON public.appointments
FOR SELECT
TO authenticated
USING (
    provider_id IN (
        SELECT id FROM public.service_providers 
        WHERE user_id = auth.uid()
    )
);

-- Pattern 2: Simple user ownership for reviews
CREATE POLICY "users_manage_own_reviews"
ON public.reviews
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Public read for reviews
CREATE POLICY "public_can_read_reviews"
ON public.reviews
FOR SELECT
TO public
USING (true);

-- 8. Triggers
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE TRIGGER on_review_created_update_rating
    AFTER INSERT OR UPDATE ON public.reviews
    FOR EACH ROW EXECUTE FUNCTION public.update_provider_rating();

CREATE TRIGGER on_appointment_booked_update_slot
    AFTER INSERT ON public.appointments
    FOR EACH ROW EXECUTE FUNCTION public.handle_appointment_booking();

-- 9. Sample Data
DO $$
DECLARE
    admin_uuid UUID := gen_random_uuid();
    customer_uuid UUID := gen_random_uuid();
    provider_uuid UUID := gen_random_uuid();
    provider_id UUID := gen_random_uuid();
    service1_id UUID := gen_random_uuid();
    service2_id UUID := gen_random_uuid();
    appointment_id UUID := gen_random_uuid();
BEGIN
    -- Create auth users with complete required fields
    INSERT INTO auth.users (
        id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
        created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
        is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
        recovery_token, recovery_sent_at, email_change_token_new, email_change,
        email_change_sent_at, email_change_token_current, email_change_confirm_status,
        reauthentication_token, reauthentication_sent_at, phone, phone_change,
        phone_change_token, phone_change_sent_at
    ) VALUES
        (admin_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'admin@appointment.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Admin User", "role": "admin"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        
        (customer_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'customer@example.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "John Customer", "role": "customer"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        
        (provider_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'provider@beauty.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Beauty Provider", "role": "provider"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null);

    -- User profiles will be created automatically by trigger

    -- Create service provider
    INSERT INTO public.service_providers (id, user_id, name, business_name, description, phone_number, email)
    VALUES (
        provider_id, 
        provider_uuid, 
        'Beauty Salon Pro', 
        'Premium Beauty Services', 
        'Professional beauty and wellness services',
        '+1-555-0123',
        'provider@beauty.com'
    );

    -- Create services
    INSERT INTO public.services (id, provider_id, name, description, duration_minutes, price) VALUES
        (service1_id, provider_id, 'Haircut & Styling', 'Professional haircut with styling', 60, 45.00),
        (service2_id, provider_id, 'Facial Treatment', 'Deep cleansing facial with moisturizing', 90, 75.00);

    -- Create working hours
    INSERT INTO public.provider_working_hours (provider_id, day_of_week, start_time, end_time) VALUES
        (provider_id, 'monday', '09:00', '17:00'),
        (provider_id, 'tuesday', '09:00', '17:00'),
        (provider_id, 'wednesday', '09:00', '17:00'),
        (provider_id, 'thursday', '09:00', '17:00'),
        (provider_id, 'friday', '09:00', '17:00'),
        (provider_id, 'saturday', '10:00', '16:00');

    -- Create available slots for the next week
    INSERT INTO public.available_slots (provider_id, slot_datetime, duration_minutes)
    SELECT 
        provider_id,
        (CURRENT_DATE + interval '1 day') + (hour_slot || ':00:00')::interval,
        60
    FROM generate_series(9, 16) AS hour_slot;

    -- Create sample appointment
    INSERT INTO public.appointments (id, user_id, service_id, provider_id, appointment_datetime, total_amount, notes)
    VALUES (
        appointment_id,
        customer_uuid,
        service1_id,
        provider_id,
        (CURRENT_DATE + interval '2 days') + interval '10 hours',
        45.00,
        'First time customer - please provide consultation'
    );

    -- Create sample review
    INSERT INTO public.reviews (appointment_id, user_id, provider_id, rating, comment)
    VALUES (
        appointment_id,
        customer_uuid,
        provider_id,
        5,
        'Excellent service! Very professional and friendly staff.'
    );

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key error: %', SQLERRM;
    WHEN unique_violation THEN
        RAISE NOTICE 'Unique constraint error: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;

-- 10. Views for easier data access
CREATE VIEW public.appointments_with_details AS
SELECT 
    a.id,
    a.appointment_datetime,
    a.status,
    a.notes,
    a.total_amount,
    a.created_at,
    up.full_name AS customer_name,
    up.phone_number AS customer_phone,
    s.name AS service_name,
    s.duration_minutes,
    s.price AS service_price,
    sp.name AS provider_name,
    sp.business_name AS provider_business_name
FROM public.appointments a
JOIN public.user_profiles up ON a.user_id = up.id
JOIN public.services s ON a.service_id = s.id
JOIN public.service_providers sp ON a.provider_id = sp.id;

-- Grant necessary permissions on views
GRANT SELECT ON public.appointments_with_details TO authenticated;