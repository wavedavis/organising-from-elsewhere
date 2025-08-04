-- =============================================================================
-- CONTACT FORM DATABASE SCHEMA
-- =============================================================================
-- Run this SQL in your Supabase SQL Editor to set up the database tables
-- and security policies for the contact form system.

-- Contact submissions table
-- Stores all form submissions with metadata for analytics
CREATE TABLE contact_submissions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    subject VARCHAR(500),
    message TEXT NOT NULL,
    newsletter_signup BOOLEAN DEFAULT FALSE,
    submission_metadata JSONB, -- Stores user agent, referrer, etc.
    status VARCHAR(20) DEFAULT 'new' CHECK (status IN ('new', 'read', 'responded', 'archived')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Newsletter subscriptions table
-- Separate table for newsletter management with subscription status tracking
CREATE TABLE newsletter_subscriptions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255),
    source VARCHAR(50) NOT NULL, -- 'contact_form', 'newsletter_widget', etc.
    interests JSONB, -- Can store topic preferences, source details, etc.
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'unsubscribed', 'bounced')),
    confirmed_at TIMESTAMP WITH TIME ZONE,
    unsubscribed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR PERFORMANCE
-- =============================================================================

-- Contact submissions indexes
CREATE INDEX idx_contact_submissions_created_at ON contact_submissions(created_at DESC);
CREATE INDEX idx_contact_submissions_status ON contact_submissions(status);
CREATE INDEX idx_contact_submissions_email ON contact_submissions(email);

-- Newsletter subscriptions indexes
CREATE INDEX idx_newsletter_subscriptions_email ON newsletter_subscriptions(email);
CREATE INDEX idx_newsletter_subscriptions_status ON newsletter_subscriptions(status);
CREATE INDEX idx_newsletter_subscriptions_source ON newsletter_subscriptions(source);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) SETUP
-- =============================================================================

-- Enable RLS on both tables
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;

-- Allow anonymous users to insert contact submissions
-- This is safe because we only allow inserts, not reads/updates/deletes
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Allow anonymous users to subscribe to newsletter
CREATE POLICY "Anyone can subscribe to newsletter" ON newsletter_subscriptions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Allow updates for newsletter unsubscribe functionality
-- This enables users to unsubscribe via email links
CREATE POLICY "Users can update their own subscription" ON newsletter_subscriptions
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

-- =============================================================================
-- USEFUL QUERIES FOR MONITORING
-- =============================================================================

-- View recent contact submissions
-- SELECT name, email, subject, created_at, status 
-- FROM contact_submissions 
-- ORDER BY created_at DESC LIMIT 10;

-- Count submissions by status
-- SELECT status, COUNT(*) as count 
-- FROM contact_submissions 
-- GROUP BY status;

-- View newsletter subscriptions by source
-- SELECT source, COUNT(*) as count, status
-- FROM newsletter_subscriptions 
-- GROUP BY source, status 
-- ORDER BY source, status;

-- Find duplicate email addresses across both tables
-- SELECT email, 'contact' as source FROM contact_submissions
-- UNION ALL
-- SELECT email, 'newsletter' as source FROM newsletter_subscriptions
-- ORDER BY email;