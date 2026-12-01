# CICT Org Fair

**Live web app:** https://jesseantoinetacluyan-max.github.io/org-fair/

This repository contains the CICT Org Fair Flutter application and the Sanity Studio schema used for the Unit 8 assignment.

- Flutter app: repository root
- Sanity Studio source: `sanity_studio/`
- CMS: Sanity Content Lake, `production` public dataset

The app reads published fair events from the hosted Sanity Content API. The dataset is public because the event information is intended for the public app. No CMS token is embedded in the Flutter app.

The previous local Strapi installation is preserved separately on the developer's computer. Its seven published Fair Events were exported for import into Sanity. The source database was accessed read-only.
