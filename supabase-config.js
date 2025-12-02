// ------------------------------
// Supabase Configuration
// ------------------------------


window.SUPABASE_URL = "https://gpqznkfyjnewrmxefcfv.supabase.co";


window.SUPABASE_ANON_KEY = "sb_publishable_HTiK6jcQndmCQNwfx9NI8w_ThBpUZso";

window.supabaseClient = supabase.createClient(
    window.SUPABASE_URL,
    window.SUPABASE_ANON_KEY
);