-- ============================================================================
-- SuwaMathaka (සුවමතක) — Supabase PostgreSQL Schema
-- Senior Citizen Medication Reminder & Caregiver Monitoring (Sri Lanka)
-- ============================================================================

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. SENIOR PROFILES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.senior_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL DEFAULT 'Amma / Thaththa',
    language_pref TEXT NOT NULL DEFAULT 'si' CHECK (language_pref IN ('si', 'ta', 'en')),
    pairing_code CHAR(6) NOT NULL UNIQUE,
    caregiver_phone TEXT,
    timezone TEXT NOT NULL DEFAULT 'Asia/Colombo',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_senior_profiles_pairing_code
    ON public.senior_profiles(pairing_code);

-- ----------------------------------------------------------------------------
-- 2. CAREGIVER LINKS (Maps caregiver auth users to senior profiles)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.caregiver_links (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    senior_id UUID NOT NULL REFERENCES public.senior_profiles(id) ON DELETE CASCADE,
    caregiver_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    relationship TEXT DEFAULT 'Child',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (senior_id, caregiver_user_id)
);

CREATE INDEX IF NOT EXISTS idx_caregiver_links_senior
    ON public.caregiver_links(senior_id);
CREATE INDEX IF NOT EXISTS idx_caregiver_links_caregiver
    ON public.caregiver_links(caregiver_user_id);

-- ----------------------------------------------------------------------------
-- 3. MEDICATIONS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.medications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    senior_id UUID NOT NULL REFERENCES public.senior_profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    visual_desc_si TEXT NOT NULL DEFAULT '',
    visual_desc_ta TEXT NOT NULL DEFAULT '',
    visual_desc_en TEXT NOT NULL DEFAULT '',
    pill_image_url TEXT,
    dosage_text TEXT NOT NULL DEFAULT '1 tablet',
    meal_timing TEXT NOT NULL DEFAULT 'after_meal'
        CHECK (meal_timing IN ('before_meal', 'after_meal', 'with_meal')),
    -- Array of 24h strings e.g. ARRAY['07:30', '13:00', '20:00']
    schedule_times TEXT[] NOT NULL DEFAULT ARRAY['08:00'],
    stock_count INTEGER NOT NULL DEFAULT 30 CHECK (stock_count >= 0),
    refill_threshold INTEGER NOT NULL DEFAULT 6 CHECK (refill_threshold >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_medications_senior_active
    ON public.medications(senior_id, is_active);

-- ----------------------------------------------------------------------------
-- 4. DOSE LOGS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.dose_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    medication_id UUID NOT NULL REFERENCES public.medications(id) ON DELETE CASCADE,
    senior_id UUID NOT NULL REFERENCES public.senior_profiles(id) ON DELETE CASCADE,
    scheduled_time TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('taken', 'snoozed', 'missed')),
    action_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    snooze_count INTEGER NOT NULL DEFAULT 0,
    synced BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_dose_logs_senior_scheduled
    ON public.dose_logs(senior_id, scheduled_time DESC);
CREATE INDEX IF NOT EXISTS idx_dose_logs_medication
    ON public.dose_logs(medication_id);

-- ----------------------------------------------------------------------------
-- 5. CLINIC APPOINTMENTS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.clinic_appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    senior_id UUID NOT NULL REFERENCES public.senior_profiles(id) ON DELETE CASCADE,
    hospital_or_doctor TEXT NOT NULL,
    appointment_date TIMESTAMPTZ NOT NULL,
    notes TEXT DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_clinic_appointments_senior_date
    ON public.clinic_appointments(senior_id, appointment_date ASC);

-- ----------------------------------------------------------------------------
-- 6. UPDATED_AT TRIGGER FUNCTION
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_senior_profiles_updated_at ON public.senior_profiles;
CREATE TRIGGER trg_senior_profiles_updated_at
    BEFORE UPDATE ON public.senior_profiles
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_medications_updated_at ON public.medications;
CREATE TRIGGER trg_medications_updated_at
    BEFORE UPDATE ON public.medications
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_clinic_appointments_updated_at ON public.clinic_appointments;
CREATE TRIGGER trg_clinic_appointments_updated_at
    BEFORE UPDATE ON public.clinic_appointments
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ----------------------------------------------------------------------------
-- 7. ROW LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------
ALTER TABLE public.senior_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.caregiver_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dose_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clinic_appointments ENABLE ROW LEVEL SECURITY;

-- Helper function: checks if current user is the senior OR a linked caregiver
CREATE OR REPLACE FUNCTION public.is_senior_or_caregiver(target_senior_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (
        auth.uid() = target_senior_id
        OR EXISTS (
            SELECT 1 FROM public.caregiver_links cl
            WHERE cl.senior_id = target_senior_id
              AND cl.caregiver_user_id = auth.uid()
        )
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- senior_profiles policies
CREATE POLICY "Seniors and linked caregivers can view profile"
    ON public.senior_profiles FOR SELECT
    USING (public.is_senior_or_caregiver(id));

CREATE POLICY "Senior can insert own profile"
    ON public.senior_profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

CREATE POLICY "Seniors and linked caregivers can update profile"
    ON public.senior_profiles FOR UPDATE
    USING (public.is_senior_or_caregiver(id));

-- caregiver_links policies
CREATE POLICY "Caregiver or senior can view links"
    ON public.caregiver_links FOR SELECT
    USING (auth.uid() = senior_id OR auth.uid() = caregiver_user_id);

CREATE POLICY "Caregiver can link themselves"
    ON public.caregiver_links FOR INSERT
    WITH CHECK (auth.uid() = caregiver_user_id);

-- medications policies
CREATE POLICY "Seniors and caregivers can view medications"
    ON public.medications FOR SELECT
    USING (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can insert medications"
    ON public.medications FOR INSERT
    WITH CHECK (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can update medications"
    ON public.medications FOR UPDATE
    USING (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can delete medications"
    ON public.medications FOR DELETE
    USING (public.is_senior_or_caregiver(senior_id));

-- dose_logs policies
CREATE POLICY "Seniors and caregivers can view dose logs"
    ON public.dose_logs FOR SELECT
    USING (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can insert dose logs"
    ON public.dose_logs FOR INSERT
    WITH CHECK (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can update dose logs"
    ON public.dose_logs FOR UPDATE
    USING (public.is_senior_or_caregiver(senior_id));

-- clinic_appointments policies
CREATE POLICY "Seniors and caregivers can view clinics"
    ON public.clinic_appointments FOR SELECT
    USING (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can insert clinics"
    ON public.clinic_appointments FOR INSERT
    WITH CHECK (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can update clinics"
    ON public.clinic_appointments FOR UPDATE
    USING (public.is_senior_or_caregiver(senior_id));

CREATE POLICY "Seniors and caregivers can delete clinics"
    ON public.clinic_appointments FOR DELETE
    USING (public.is_senior_or_caregiver(senior_id));

-- ----------------------------------------------------------------------------
-- 8. REALTIME PUBLICATION
-- ----------------------------------------------------------------------------
ALTER PUBLICATION supabase_realtime ADD TABLE public.medications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.clinic_appointments;
ALTER PUBLICATION supabase_realtime ADD TABLE public.dose_logs;
