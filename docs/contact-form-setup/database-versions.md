# Database Schema Versions

There are two versions of the database schema available:

## 1. Simple Schema (Recommended for new setups)
**Location**: `docs/contact-form-setup/database-schema.sql`

**Features**:
- Basic contact submissions and newsletter tables
- Simple RLS policies for anonymous access
- Direct table inserts (no functions)
- Minimal complexity

**Use when**:
- Setting up the contact form for the first time
- You want the simplest working solution
- Following the main implementation guide

## 2. Comprehensive Schema (Advanced)
**Location**: `supabase/migrations/001_initial_schema.sql`

**Features**:
- All features from simple schema PLUS:
- Database functions with validation and rate limiting
- Admin helper functions for statistics
- More sophisticated RLS policies with role-based access
- Built-in anti-spam rate limiting
- Admin dashboard query functions

**Use when**:
- You need advanced features like rate limiting
- You want admin functions for managing submissions
- You plan to build an admin dashboard
- You prefer database-level validation

## Which to Choose?

### For Most Users: Simple Schema
The simple schema in `database-schema.sql` is recommended because:
- ✅ Matches the current working implementation
- ✅ Easier to understand and maintain
- ✅ Direct table access (what we're currently using)
- ✅ Fewer moving parts to debug

### For Advanced Users: Comprehensive Schema
The comprehensive schema in `supabase/migrations/001_initial_schema.sql` provides:
- ✅ Built-in rate limiting and validation
- ✅ Admin functions for dashboard building
- ✅ More sophisticated security policies
- ⚠️ Requires switching from direct inserts to function calls
- ⚠️ More complex to troubleshoot

## Migration Path

If you start with the simple schema and later want advanced features:

1. **Current working system uses simple schema**
2. **To upgrade to comprehensive schema**:
   - Run the comprehensive schema SQL
   - Update `src/lib/supabase.ts` to use `handle_contact_submission()` function instead of direct inserts
   - Test thoroughly

## Current Implementation Status

✅ **Currently using**: Simple schema approach with direct table inserts
✅ **Working perfectly**: Contact form submissions and email notifications
📋 **Available upgrade path**: Comprehensive schema ready when needed