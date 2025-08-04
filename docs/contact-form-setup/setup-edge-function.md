# Email Notifications Setup via Supabase Edge Functions

The email notification system has been implemented using Supabase Edge Functions for reliability. Here's how to complete the setup:

## 1. Deploy the Edge Function

```bash
# Install Supabase CLI if not already installed
npm install -g supabase

# Login to Supabase (follow prompts)
supabase login

# Link your project (use your project reference ID)
supabase link --project-ref YOUR_PROJECT_REF

# Deploy the Edge Function
supabase functions deploy send-notification-email
```

## 2. Set Environment Variables

In your Supabase dashboard:

1. Go to **Project Settings** → **Edge Functions**
2. Add the following environment variable:
   - **Key**: `RESEND_API_KEY`
   - **Value**: Your Resend API key

## 3. Test the Setup

After deployment, test by submitting the contact form. You should:

1. See the form submission in your `contact_submissions` table
2. Receive an email notification at `wolfgang@organisingfromelsewhere.org`
3. See success in browser console (or error logs if something fails)

## 4. Customization Options

### Change Email Settings

Edit `supabase/functions/send-notification-email/index.ts`:

```typescript
// Change 'from' email (requires verified domain)
from: 'contact@organisingfromelsewhere.org',

// Change recipient
to: 'your-email@domain.com',

// Customize email template
html: `...your custom HTML...`
```

### Add Domain Verification

To use a custom 'from' address:

1. In Resend dashboard, add your domain
2. Set up DNS records as instructed
3. Update the `from` field in the Edge Function

## 5. Error Handling

The system is designed to be resilient:

- Form submissions work even if email delivery fails
- Email errors are logged but don't break the user experience
- Non-fatal errors are logged to console for debugging

## How It Works

1. User submits contact form
2. Data is stored in Supabase database
3. Edge Function is invoked with the submission data
4. Edge Function calls Resend API to send notification email
5. Success/failure is logged (email failure doesn't affect form submission)

This approach is more reliable than database triggers because:
- Edge Functions have better external API access
- Error handling is more robust
- Easier to debug and maintain
- Can be easily extended for additional functionality