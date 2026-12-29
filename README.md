# CYF Program Planner

Plan CYF fellowship programs, assign volunteers, and share published schedules. The interface draws on the Youth Camp 2026 **#SEEN** theme, *Fully Known, Created for Good* (Ephesians 2:10).

The planner runs as a static website and uses Supabase Auth and PostgreSQL for editor access and shared program history.

## Using the planner

- Browse past and upcoming programs by month. New programs and duplicates start on the next available Friday. The editor warns you if the selected date already has a program.
- Choose activities from the **Program flow** dropdowns or add a custom activity. **Assigned duties** follows the activities and order of the flow. Use the duty dropdowns to choose who is assigned.
- Choose **Theo, Akeila, or Roumayne** as worship lead. Singers and instrumentalists have separate roster lists.
- Use **Save draft** to keep a program private to editors. Use **Publish program** and **Copy program link** to share a read-only page. Published programs are publicly readable. Linked song lineups follow their own Google Docs sharing permissions.

## Set up Supabase

If your project is already configured, keep your existing `config.js` and skip to **Run locally** or **Deploy to GitHub Pages**. Reusing the same Supabase project keeps your saved programs available.

1. Create a Supabase project. In **SQL Editor**, run the full contents of `schema.sql` once to create the tables, seed the roster, and install access policies.
2. In **Authentication → Users**, create an account for each editor. Copy each user's UID and add it to `cyf_editors` in **Table Editor**, or run this SQL with that UID.

   ```sql
   insert into public.cyf_editors (user_id)
   values ('PASTE-USER-UUID-HERE');
   ```

3. Enter the project URL and browser-safe publishable key in `config.js`. Keep database passwords, secret keys, and service-role keys out of the repository.

   ```js
   window.CYF_CONFIG = {
     url: 'https://YOUR-PROJECT-REF.supabase.co',
     publishableKey: 'YOUR-PUBLISHABLE-KEY'
   };
   ```

## Run locally

Open a terminal in the folder containing `index.html` and run:

```bash
python -m http.server 8000
```

Open [localhost:8000](http://localhost:8000) and sign in with the editor account you created in Supabase.

## Deploy to GitHub Pages

1. Commit and push the redesigned `index.html`, configured `config.js`, `schema.sql`, and this README to the repository root.
2. In GitHub, open **Settings → Pages**. Choose **Deploy from a branch**, select **main** and **/ (root)**, then click **Save**. On GitHub Free, this requires a public repository.
3. Open the deployed URL shown under **Settings → Pages**. Use that deployed site when copying links for other people.
4. Sign in, save a draft, refresh, and reopen it under its scheduled month. Once a program is ready to share, publish it and verify its link in a private browser window.
