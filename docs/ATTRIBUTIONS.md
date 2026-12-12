# Image and media attributions

All media committed under `backend/media/` is original work created for the
ParaBloom demo. The product names, brand names, packshots, category images and
banners are fictional and brand-neutral. No real trademarks, logos or
third-party photographs are used or reproduced.

## Generated assets

`tools/generate_assets.py` deterministically produces the full media set from
geometric shapes drawn with Pillow; no external image is downloaded and no
paid service is used. Re-running the script overwrites the files with identical
output.

| Asset group | Count | Location |
|---|---|---|
| Product packshots (3-4 views per product) | 195 | `backend/media/products/` |
| Category images | 7 | `backend/media/categories/` |
| Promotional banners (1200x500) | 5 | `backend/media/banners/` |
| Fictional brand wordmarks | 12 | `backend/media/brands/` |

Each asset is committed in three formats: editable SVG source, PNG raster and
WebP raster (219 files of each format in total). The backend serves them
publicly at `/media/**`.

## Palette

The generated artwork uses the ParaBloom palette (`#3B1C4A`, `#7B3FA0`,
`#F4EDF9`, `#FFFFFF`, `#D64572`) so it stays consistent with the app and the
static admin panel.

## Real photographs added later

Admin uploads (`POST /api/admin/products/{id}/images` and
`POST /api/admin/banners`) accept JPEG or PNG files up to 5 MB. Before
committing any real photograph to the repository, list it here with:

- the file name and path;
- the source URL;
- the author or photographer;
- the licence, including any attribution required by that licence.

Unsplash, Pexels and Wikimedia Commons CC0 assets are acceptable only after
this attribution table is updated. Do not upload images of identifiable people
or real product packaging without the necessary rights.
