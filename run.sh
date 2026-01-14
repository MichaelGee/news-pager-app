#!/bin/bash

# AI News Pager - Flutter Run Script
# This script runs the Flutter app with the required environment variables

SUPABASE_URL="https://injcwqbdnslntjzvvoki.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImluamN3cWJkbnNsbnRqenZ2b2tpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgzMTIzOTYsImV4cCI6MjA4Mzg4ODM5Nn0.g0dv_-K_1F3z6mm_7DTHJVuksK9n6wDMRqCE0TpWol4"

echo "🚀 Starting AI News Pager..."
echo "📡 Supabase URL: $SUPABASE_URL"
echo ""

flutter run \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
