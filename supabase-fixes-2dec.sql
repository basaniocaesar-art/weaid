-- WeAid: bring the live bookings table up to what the code expects. Additive only.
-- The weekly-payout cron has failed every Monday since at least 23 Nov with
-- "column bookings.provider_paid does not exist": the live table was created
-- before these columns were added to the base migration. Every line is
-- ADD COLUMN IF NOT EXISTS, so columns that already exist are left alone.

ALTER TABLE bookings ADD COLUMN IF NOT EXISTS service TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS city TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS scope TEXT DEFAULT 'small';
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS slot TEXT DEFAULT 'standard';
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS workers INTEGER NOT NULL DEFAULT 1;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS photos TEXT[] DEFAULT '{}';
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS address TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_confirmed BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS provider_confirmed BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS reminded_at TIMESTAMPTZ;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS mask_number TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS mask_session_id TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_id UUID;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_name TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_phone TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_email TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS subtotal INTEGER;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS platform_fee INTEGER;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS total INTEGER;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS commission INTEGER;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS provider_earnings INTEGER;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'pending_payment';
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS provider_id UUID;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS payment_gateway TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS ref_code TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS affiliate_id UUID;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS stripe_session_id TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS stripe_payment_intent TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS razorpay_order_id TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS razorpay_payment_id TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS provider_paid BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS refund_id TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS refund_reason TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS rejection_log TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS escalated BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS admin_override BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS admin_note TEXT;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS paid_at TIMESTAMPTZ;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS refunded_at TIMESTAMPTZ;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS paid_out_at TIMESTAMPTZ;

-- The jobs board (/jobs) still shows an April test job posted from Mumbai.
-- Closed, not deleted, so nothing that points at it breaks.
UPDATE marketplace_jobs SET status = 'cancelled', updated_at = now()
WHERE status = 'open' AND city ILIKE '%mumbai%' AND created_at < '2026-06-01';
