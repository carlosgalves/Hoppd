-- Public images of verified beers and breweries (ADR 0012).
-- Apps open a file by its address. Nobody lists, uploads, changes or deletes.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('catalog', 'catalog', true, 512000, array['image/webp']);
