# Lab 06 — Backups, Users, and Safety

The day something gets deleted. Take the backup first,
break it on purpose, and bring it back. About 60 minutes.

## The drill

1. **Back up.** `bash labs/06-backups-users-and-safety/backup.sh`
   writes a timestamped custom-format dump to `backups/`
   (about 3 MB). It holds the schema and the data,
   including any constraints Lab 04 added.
2. **Write down what "whole" looks like.** 404 reviews,
   100,002 orders — or 402, if you did Lab 04. The restore
   is only proven if the numbers after match the numbers
   before, and "before" is a number you recorded.
3. **The accident.** `DROP TABLE reviews;` — really. Then
   prove it is gone: `relation "reviews" does not exist`.
   There is no undo. There is no recycle bin. There is
   only the backup from step 1.
4. **Restore it.** `bash labs/06-backups-users-and-safety/restore.sh
   backups/chaosdb-*.dump` drops the database, recreates it,
   loads the dump, and runs `check-db.sh`. The counts must
   match step 2 exactly.
5. **Least privilege.** `psql -f labs/06-backups-users-and-safety/roles.sql`
   creates two login roles: `shop_read` (SELECT only — the
   reporting user) and `shop_write` (SELECT, INSERT, UPDATE,
   DELETE — the application user, deliberately no DROP or
   ALTER). Test them: `shop_read`'s DELETE fails with
   `permission denied`; `shop_write`'s DROP fails with
   `must be owner`.
6. **Transactions.** `BEGIN; UPDATE ...; ROLLBACK;` — the
   only undo in SQL, and it only works inside a transaction
   you started. Compare with step 3.

## What you learn

- **A backup you have never restored is a rumour, not a
  backup.** Restoring it is the lab. Everything else is
  commentary.
- **The dump does not contain roles.** Users live in the
  system catalogs, not in a database dump. After a
  full-server loss you recreate them from `roles.sql` — keep
  that file with the backup.
- **Least privilege is a real control.** The reporting user
  cannot delete data, no matter what query it runs. The
  application user can change rows but cannot change the
  schema.
- **Destructive statements belong in transactions.**
  `BEGIN; DROP TABLE reviews; ROLLBACK;` leaves the table
  intact. Make it a habit.

## Check your work

- [ ] `backups/` contains a `.dump` file from today.
- [ ] After the restore, both counts match what you wrote
      down.
- [ ] `shop_read` can SELECT and cannot DELETE.
- [ ] `shop_write` can UPDATE and cannot DROP.
- [ ] The ROLLBACK demo leaves the stock unchanged.
- [ ] `check-db.sh` is green again.

The full lab README, with the exact commands and expected
output, is in the repository at
[`labs/06-backups-users-and-safety/README.md`](https://github.com/NetworkNerd1337/Select-Star-From-Chaos/blob/main/labs/06-backups-users-and-safety/README.md).

**Next:** [Capstone](Capstone)
