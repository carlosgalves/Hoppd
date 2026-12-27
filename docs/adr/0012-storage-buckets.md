# 0012: Storage buckets, folders and image size

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-25 (blocking other Users was removed); 2026-12-26 (folders in each bucket; one size of each image instead of two; reviews have no photos; buckets accept only WebP)
- **Decision owner:** Maintainer

## Context

Hoppd stores beer and brewery images, and avatars. The free plan gives [1 GB of storage](https://supabase.com/docs/guides/platform/billing-on-supabase) and [5 GB of traffic](https://supabase.com/pricing), and can't [resize images on the server](https://supabase.com/docs/guides/storage/serving/image-transformations). The existing app's 548 images already take 217 MB ([migration](../../.scratch/migration/spec.md)).

## Decision

| Bucket | Holds | Who can read |
|---|---|---|
| `catalog` | Images of verified beers and breweries | Everyone (public bucket) |
| `submissions` | Images of pending and rejected ones | Their submitter and Admins |
| `avatars` | Avatars | Everyone |

Each bucket has these folders:

```
catalog/
├── beers/<random>.webp
└── breweries/<random>.webp

submissions/<user_id>/
├── beers/<random>.webp
└── breweries/<random>.webp

avatars/<user_id>/<random>.webp
```

- **What Users upload is in a folder named after their ID**, so one rule covers it: a User uploads only to their own folder. The ID is no secret, because it is also the key of the public profile.
- **`catalog` has no User folders**, so an image doesn't show who submitted it.
- **`beers` and `breweries` are apart**, so that a file's folder says which table it belongs to.
- Files outside these folders are refused.
- The last two buckets are private, with the same rules on files as on the rows they belong to.
- Verifying a submission moves its image to `catalog`, with the same name and without the User folder.
- **One size of each image**, made on the device before upload: WebP, with a longest side of 800 px and up to 150 KB. Lists and pages use the same file.
- **A picked photo can be up to 20 MB.** It never leaves the device at that size; the limit only keeps the app from running out of memory. A larger one is refused with a message that says the limit.
- Each bucket [limits file size and type](https://supabase.com/docs/guides/storage/uploads/file-limits) on the server: only `image/webp`, 500 KB at most for each stored file.
- File names are random, and never contain a username or email address. A changed image gets a new name, so copies can be cached for a long time.
- The database row decides whether an image exists. Deleting the row also records its files for deletion ([0011](0011-where-server-rules-run.md)), and a daily job removes them and any file that no row uses.

## Consequences

- At 150 KB each, 1 GB holds about 6,600 images. At 75% full, the maintainer decides between smaller images and Supabase Pro.
- Lists download more than they need: up to 4.5 MB for 30 beers seen for the first time. Images kept on the device ([0009](0009-offline-first-and-realtime.md)) make this rare.
- Private images can't share a public cache, so they use more of the traffic allowance.
- After account deletion, files can exist for up to a day, though nobody can open them.
- Someone who bypasses the app can upload a photo that still holds its location. That affects only their own photo.

## To check while building

- That the [`image`](https://pub.dev/packages/image) package ([0019](0019-client-building-blocks.md)) writes [WebP](https://developers.google.com/speed/webp) with transparency fast enough and within this size, on both the web and Android. Images without a background need it (R-AI-20), and PNG would exceed the size.

## Alternatives considered

- Two sizes of each image, large and small: lists would load faster, but each image would be two files to upload, copy and delete, and take twice the space.
- One folder for each beer or brewery: each has only one image, and a submission can be uploaded before its row exists.
- Folders for pending and rejected: a file would have to move whenever the status changed.
- PNG: lossless, so photos are several times larger. SVG: for drawn shapes, not photos, and it [can contain scripts](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/script).
- Storing files of up to 5 MB: 1 GB would hold about 200 of them, and lists would load slowly on a phone.
- A 5 MB limit on picked photos: phone cameras often exceed it, so people would be refused for no gain.
- One bucket for everything: a mistake in one rule would expose every private image.
- Only public buckets with random names: a link would keep working after a change of visibility.
- Cloudflare R2 for images: more space, but Row Level Security wouldn't protect them.

## References

- [Supabase Storage buckets](https://supabase.com/docs/guides/storage/buckets/fundamentals), [access control](https://supabase.com/docs/guides/storage/security/access-control) and [file limits](https://supabase.com/docs/guides/storage/uploads/file-limits)
- [Supabase image transformations](https://supabase.com/docs/guides/storage/serving/image-transformations)
- [Supabase pricing](https://supabase.com/pricing)
- [WebP](https://developers.google.com/speed/webp)
- [MDN: scripts in SVG](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/script)
