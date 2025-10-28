

import { createClient } from '@supabase/supabase-js';
import type { Database } from '../types';

// The user's Supabase credentials, permanently set as requested.
const supabaseUrl = 'https://fvsbxitwsqfgkscaosgy.supabase.co';
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ2c2J4aXR3c3FmZ2tzY2Fvc2d5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc4NTA5NDgsImV4cCI6MjA3MzQyNjk0OH0.X_uLNGBC9NTxxN_sprlMHohSiKGdNTeUwE4kyW-VuLk';

// Create and export the Supabase client.
export const supabase = createClient<Database>(supabaseUrl, supabaseKey);