import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.PUBLIC_SUPABASE_URL
const supabaseAnonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables. Please check your .env file.')
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    persistSession: false, // We don't need persistent sessions for forms
    autoRefreshToken: false,
    detectSessionInUrl: false
  }
})

// Type definitions for our database schema
export interface ContactSubmission {
  id: string
  name: string
  email: string
  subject: string | null
  message: string
  newsletter_signup: boolean
  submission_metadata: Record<string, any> | null
  status: 'new' | 'read' | 'responded' | 'archived'
  created_at: string
  updated_at: string
}

export interface NewsletterSubscription {
  id: string
  email: string
  name: string | null
  source: string
  interests: Record<string, any> | null
  status: 'active' | 'unsubscribed' | 'bounced'
  confirmed_at: string | null
  unsubscribed_at: string | null
  created_at: string
  updated_at: string
}

// Helper function to handle form submissions (direct insert method)
export async function submitContactForm(data: {
  name: string
  email: string
  subject: string | null
  message: string
  newsletter: boolean
}) {
  const metadata = {
    userAgent: typeof navigator !== 'undefined' ? navigator.userAgent : '',
    timestamp: new Date().toISOString(),
    referrer: typeof document !== 'undefined' ? document.referrer : '',
    url: typeof window !== 'undefined' ? window.location.href : ''
  }

  // Insert contact submission directly (without .select() for security)
  const { error: contactError } = await supabase
    .from('contact_submissions')
    .insert({
      name: data.name,
      email: data.email,
      subject: data.subject,
      message: data.message,
      newsletter_signup: data.newsletter,
      submission_metadata: metadata
    })

  // Create record object for email notification since we can't select it back
  const contactResult = {
    name: data.name,
    email: data.email,
    subject: data.subject,
    message: data.message,
    newsletter_signup: data.newsletter
  }

  if (contactError) {
    throw new Error(contactError.message)
  }

  // Send email notification via Edge Function
  try {
    const { error: emailError } = await supabase.functions.invoke('send-notification-email', {
      body: { record: contactResult },
    })

    if (emailError) {
      console.error('Email notification error (non-fatal):', emailError)
      // Don't fail the submission if email fails
    }
  } catch (emailError) {
    console.error('Email notification error (non-fatal):', emailError)
    // Don't fail the submission if email fails
  }

  // Handle newsletter signup if requested
  if (data.newsletter) {
    const { error: newsletterError } = await supabase
      .from('newsletter_subscriptions')
      .insert({
        email: data.email,
        name: data.name,
        source: 'contact_form',
        interests: { contact_subject: data.subject }
      })
      .onConflict('email')
      // Note: onConflict with upsert logic would need to be handled differently
      // For now, we'll just ignore conflicts
    
    // Ignore newsletter conflicts (email already subscribed)
    if (newsletterError && !newsletterError.message.includes('duplicate key')) {
      console.warn('Newsletter signup failed:', newsletterError.message)
    }
  }

  return true // Success indicator since we don't have the ID
}

// Helper function for newsletter subscriptions (direct insert method)
export async function subscribeToNewsletter(email: string, name?: string) {
  const { data, error } = await supabase
    .from('newsletter_subscriptions')
    .insert({
      email: email,
      name: name || null,
      source: 'newsletter_form',
      interests: { source: 'newsletter_widget' }
    })
    .select()
    .single()

  if (error) {
    // If it's a duplicate email, that's okay
    if (error.message.includes('duplicate key')) {
      return { message: 'Already subscribed' }
    }
    throw new Error(error.message)
  }

  return data
}

// Helper function for unsubscribing
export async function unsubscribeFromNewsletter(email: string) {
  const { error } = await supabase
    .from('newsletter_subscriptions')
    .update({ 
      status: 'unsubscribed',
      unsubscribed_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    })
    .eq('email', email)

  if (error) {
    throw new Error(error.message)
  }

  return true
}