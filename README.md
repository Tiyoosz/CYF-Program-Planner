# CYF Program Planner

This frontend uses Supabase Auth and PostgreSQL for shared program history.

1. Create a Supabase project. In its SQL Editor, run the contents of `schema.sql` once to create the tables, seed the 18-person roster, and install the access rules.
2. In Authentication → Users, create each editor's email/password account. Add each user's UUID to the editor list from the SQL Editor:

   ```sql
   insert into public.cyf_editors (user_id)
   values ('PASTE-USER-UUID-HERE');
   ```

3. In `config.js`, set the project URL and the browser-safe publishable key. Keep private and service-role keys out of this file.
4. Serve this folder over HTTP (for example, run `python -m http.server 8000` in this folder and open `http://localhost:8000`). To share links across devices, host the folder on a static web host.
5. Sign in, create a program, and save a draft. Open the site in a private browser window and verify the draft stays hidden. Publish the program, copy its link, and verify that the link opens a read-only view. Refresh and browse back to its month to check that the saved program persists.

Published programs are readable by anyone with access to the site. Drafts and the roster are visible only to designated editors. The song lineup link opens Google Docs, where the document's own sharing permissions still apply.

Past entries created in the original browser-only prototype are not imported automatically. The latest supplied assignments seed new drafts. Pastor Gil and K. Aljohn are retained as existing assignments in the template and are outside the 18-member roster.
