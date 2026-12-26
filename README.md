# My Courses Notebook

Flutter notebook for courses and notes, with Supabase login, storage and an AI assistant.

## Run

Run `flutter pub get`, then `flutter run -d chrome` from this folder.
The assistant uses the Supabase `notebook-assistant` Edge Function and its
`GROQ_API_KEY` secret. Deno is only needed when developing the function locally.

## AI demonstration cases

Use sample notes and two test accounts. Record the actual result after each run.

| Case | Expected result | Actual result |
| --- | --- | --- |
| Ask about a saved note | Answer matches the note | Not recorded |
| Ask about missing information | Assistant reports insufficient information | Not recorded |
| Select a course | Answer uses that course only | Not recorded |
| Open an answer source | Opens the referenced note | Not recorded |
| Summarize or organize a note | Shows a draft without changing the note | Not recorded |
| AI service unavailable | App shows an error message | Not recorded |
