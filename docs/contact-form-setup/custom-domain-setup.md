# Custom Domain Setup for Email Notifications

This guide walks through setting up a custom domain for email notifications, allowing you to send emails from `contact@organisingfromelsewhere.org` instead of using Resend's test domain.

## Overview

Currently the system uses:
- **From**: `noreply@resend.dev` (Resend test domain)
- **To**: `mail@wolfgangwopperer.com` (verified email for testing)

After custom domain setup:
- **From**: `contact@organisingfromelsewhere.org` (your custom domain)
- **To**: `wolfgang@organisingfromelsewhere.org` (professional email)

## Prerequisites

- Domain `organisingfromelsewhere.org` with DNS management access
- Resend account with API access
- Supabase project with deployed Edge Function

## Step 1: Add Domain to Resend

1. Go to https://resend.com/domains
2. Click "Add Domain"
3. Enter `organisingfromelsewhere.org`
4. Click "Add Domain"

## Step 2: Configure DNS Records

Resend will provide DNS records to add to your domain. These typically include:

### SPF Record (TXT)
```
Name: @ (or leave blank for root domain)
Type: TXT
Value: v=spf1 include:_spf.resend.com ~all
```

### DKIM Records (CNAME)
```
Name: resend._domainkey
Type: CNAME
Value: [provided by Resend]

Name: resend2._domainkey  
Type: CNAME
Value: [provided by Resend]
```

### DMARC Record (TXT) - Optional but recommended
```
Name: _dmarc
Type: TXT
Value: v=DMARC1; p=quarantine; rua=mailto:dmarc@organisingfromelsewhere.org
```

## Step 3: Verify Domain

1. After adding DNS records, return to Resend dashboard
2. Click "Verify Domain" on your domain
3. Wait for verification (can take up to 24 hours)
4. Status should change to "Verified"

## Step 4: Update Edge Function

Once domain is verified, update the Edge Function:

```typescript
// In supabase/functions/send-notification-email/index.ts
body: JSON.stringify({
  from: 'contact@organisingfromelsewhere.org', // Custom domain
  to: 'wolfgang@organisingfromelsewhere.org',   // Professional email
  subject: `New Contact Form Submission: ${record.subject || 'No Subject'}`,
  // ... rest of email configuration
})
```

## Step 5: Deploy Updated Function

```bash
# Set environment variables if needed
export SUPABASE_ACCESS_TOKEN=your_token

# Deploy the updated function
supabase functions deploy send-notification-email
```

## Step 6: Test the Setup

1. Submit a test contact form
2. Verify email is sent from `contact@organisingfromelsewhere.org`
3. Verify email is received at `wolfgang@organisingfromelsewhere.org`
4. Check email headers for proper SPF/DKIM validation

## Troubleshooting

### Domain Verification Issues

**Problem**: Domain won't verify
**Solutions**:
- Double-check DNS records are exactly as provided by Resend
- Wait up to 24 hours for DNS propagation
- Use DNS checker tools to verify records are live
- Ensure no conflicting SPF records exist

### Email Delivery Issues

**Problem**: Emails not delivered after domain setup
**Solutions**:
- Check Resend logs for delivery status
- Verify recipient email exists and accepts mail
- Check spam/junk folders
- Review DMARC reports if configured

### SPF/DKIM Failures

**Problem**: Emails marked as spam or rejected
**Solutions**:
- Verify SPF record includes Resend
- Ensure DKIM records are correct
- Consider adding DMARC policy
- Check email content for spam indicators

## DNS Configuration Examples

### Cloudflare
```
Type: TXT, Name: @, Content: v=spf1 include:_spf.resend.com ~all
Type: CNAME, Name: resend._domainkey, Target: [resend-value]
Type: CNAME, Name: resend2._domainkey, Target: [resend-value]
```

### Google Domains
```
TXT: @ | v=spf1 include:_spf.resend.com ~all
CNAME: resend._domainkey | [resend-value]
CNAME: resend2._domainkey | [resend-value]
```

### Namecheap
```
Record Type: TXT Record
Host: @
Value: v=spf1 include:_spf.resend.com ~all
TTL: Automatic

Record Type: CNAME Record  
Host: resend._domainkey
Value: [resend-value]
TTL: Automatic
```

## Security Considerations

- **SPF**: Prevents email spoofing
- **DKIM**: Authenticates email content
- **DMARC**: Provides policy for handling failures
- **Regular monitoring**: Check delivery rates and reputation

## Monitoring and Maintenance

### Regular Checks
- Monitor email delivery rates in Resend dashboard
- Check domain reputation scores
- Review bounce and complaint rates
- Verify DNS records remain correct

### Performance Metrics
- Delivery rate (target: >98%)
- Open rate (typical: 20-25% for transactional emails)
- Bounce rate (target: <2%)
- Complaint rate (target: <0.1%)

## Rollback Plan

If issues occur with custom domain:

1. **Immediate fix**: Revert Edge Function to use test domain
   ```typescript
   from: 'noreply@resend.dev',
   to: 'mail@wolfgangwopperer.com',
   ```

2. **Redeploy function**:
   ```bash
   supabase functions deploy send-notification-email
   ```

3. **Debug domain issues** while test emails continue working

## Future Enhancements

After custom domain is working:
- Set up multiple email templates
- Add email tracking and analytics  
- Implement auto-responder functionality
- Set up email forwarding rules
- Configure additional sender addresses (e.g., `hello@`, `support@`)