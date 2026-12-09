-- Apply only AFTER the app update that uses signed receipt links is live.
-- Makes receipts unreadable without a signed link.
update storage.buckets set public = false where id = 'receipts';
