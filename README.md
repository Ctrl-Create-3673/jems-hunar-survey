# Hunar Club Survey 2026–27

Jamali English Medium School – Dholka. A student enters their ITS number, sees their name and class, and chooses:
**Continue Hunar Club for the full year** or **Go back to regular classes**.

- `index.html`: the student survey.
- `results.html`: results for school management, with counts by class, every student's answer (including who has not answered), and a CSV download. It opens only for the ITS numbers listed in the `hunar_viewers` table, which is checked on the server.
- `survey.sql`: the database part, in the Sports Meet Supabase project. Student names and classes come from `sports.student_profiles`. One answer is kept per ITS; submitting again replaces it.

The key in `config.js` is the public anon key. It can only look up one ITS at a time and save an answer. It cannot read the answers table or the allowed-viewers list.
