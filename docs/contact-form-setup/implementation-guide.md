# Contact Form Implementation Guide

## System Architecture

The contact form system uses a modern, reliable architecture:

1. **Frontend**: Astro component with client-side validation
2. **Database**: Supabase PostgreSQL with Row Level Security
3. **Email**: Supabase Edge Functions + Resend API
4. **Error Handling**: Graceful degradation (form works even if email fails)

## Prerequisites

- Supabase project set up
- Resend account with API key
- Supabase CLI installed (`brew install supabase/tap/supabase`)

## Database Setup

### 1. Create Tables

Run this SQL in your Supabase SQL Editor:

```sql
-- Contact submissions table
CREATE TABLE contact_submissions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    subject VARCHAR(500),
    message TEXT NOT NULL,
    newsletter_signup BOOLEAN DEFAULT FALSE,
    submission_metadata JSONB,
    status VARCHAR(20) DEFAULT 'new' CHECK (status IN ('new', 'read', 'responded', 'archived')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Newsletter subscriptions table
CREATE TABLE newsletter_subscriptions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255),
    source VARCHAR(50) NOT NULL,
    interests JSONB,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'unsubscribed', 'bounced')),
    confirmed_at TIMESTAMP WITH TIME ZONE,
    unsubscribed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_contact_submissions_created_at ON contact_submissions(created_at DESC);
CREATE INDEX idx_contact_submissions_status ON contact_submissions(status);
CREATE INDEX idx_newsletter_subscriptions_email ON newsletter_subscriptions(email);
CREATE INDEX idx_newsletter_subscriptions_status ON newsletter_subscriptions(status);
```

### 2. Set Up Row Level Security (RLS)

```sql
-- Enable RLS
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;

-- Allow anonymous users to insert contact submissions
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
CREATE POLICY "Users can update their own subscription" ON newsletter_subscriptions
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);
```

## Email Notification Setup

### 1. Get Resend API Key

1. Go to https://resend.com/
2. Sign up/log in
3. Go to API Keys section
4. Generate a new API key
5. Copy the key (starts with `re_`)

### 2. Deploy Edge Function

```bash
# Set your Supabase access token
export SUPABASE_ACCESS_TOKEN=your_supabase_token

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Set the Resend API key
supabase secrets set RESEND_API_KEY=your_resend_api_key

# Deploy the function
supabase functions deploy send-notification-email
```

### 3. Current Configuration

The system is currently configured for testing:
- **From**: `noreply@resend.dev` (Resend test domain)
- **To**: `mail@wolfgangwopperer.com` (verified email for testing)

## Frontend Integration

The contact form is located at `src/components/ContactForm.astro` and uses the Supabase client from `src/lib/supabase.ts`.

### Key Features

- **Client-side validation**: Form validates before submission
- **Error handling**: User-friendly error messages
- **Success feedback**: Clear confirmation of successful submission
- **Newsletter signup**: Optional checkbox integration
- **Accessibility**: Proper labels, ARIA attributes, and keyboard navigation

### Form Submission Flow

1. User fills out and submits form
2. Client-side validation runs
3. Data sent to `submitContactForm()` in `src/lib/supabase.ts`
4. Contact submission inserted into database
5. Edge Function called for email notification (non-blocking)
6. Newsletter subscription added if requested (non-blocking)
7. Success message shown to user

## Testing

### 1. Test Form Submission

1. Go to your contact form page
2. Fill out all required fields
3. Submit the form
4. Check that:
   - Success message appears
   - Data appears in `contact_submissions` table
   - Email notification received at configured address

### 2. Test Error Handling

1. Submit form with invalid email
2. Check validation messages appear
3. Try submitting while offline
4. Verify graceful error handling

## Monitoring and Logs

### Supabase Dashboard

- **Database**: Monitor submissions in Table Editor
- **Functions**: Check logs in Edge Functions section
- **Auth**: Monitor any authentication issues

### Common Log Locations

- **Edge Function logs**: Supabase Dashboard → Functions → send-notification-email → Logs
- **Browser console**: Check for client-side errors
- **Network tab**: Monitor API calls and responses

## Customization

### Email Template

Edit `supabase/functions/send-notification-email/index.ts`:

```typescript
html: \`
  <h2>New Contact Form Submission</h2>
  <p><strong>Name:</strong> \${record.name}</p>
  <p><strong>Email:</strong> \${record.email}</p>
  <!-- Add your custom HTML here -->
\`
```

### Form Fields

Modify `src/components/ContactForm.astro` to add/remove fields. Remember to:
1. Update the form HTML
2. Update the `submitContactForm` function in `src/lib/supabase.ts`
3. Update the database schema if needed
4. Update the Edge Function email template

### Styling

The form uses Tailwind CSS classes and follows the site's design system. Key classes:
- `.form-field`: Input field wrapper
- `.form-input`: Input styling
- `.form-label`: Label styling
- `.btn-primary`: Submit button styling

## Security Considerations

- **RLS Policies**: Prevent unauthorized data access
- **Input Validation**: Both client and server-side validation
- **Rate Limiting**: Consider adding rate limiting for production
- **CORS**: Properly configured for your domain
- **API Keys**: Stored securely in Supabase secrets