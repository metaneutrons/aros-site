# AROS engineering site

The public landing page for the metaneutrons AROS ecosystem. It presents the
human-facing project map at `https://aros.metaneutrons.cc/` while independently
deployed documentation and artifact services retain their own ownership
boundaries.

## Public architecture

| Public boundary | Owner |
| --- | --- |
| `aros.metaneutrons.cc/*` | this static landing page (Vercel project `aros-site`) |
| `aros.metaneutrons.cc/aros-tools/*` | the `aros-tools-docs` Vercel project, reached through a rewrite |
| `deb.metaneutrons.cc` | signed APT repository |
| `ami-rust.metaneutrons.cc` | ami-rust documentation (GitHub Pages) |
| `crates.metaneutrons.cc` | ami-rust Cargo registry |
| GitHub Releases of `aros-toolchains` | deterministic toolchain artifacts |
| `aros-images.metaneutrons.cc` | future verified system images |

`vercel.json` rewrites `/aros-tools/*` to the team-scoped production alias
`aros-tools-docs-metaneutrons.vercel.app` (plain `<name>.vercel.app` names can
belong to other accounts), so the tools documentation remains independently
deployable. The landing page is static and has no access to the release
artifacts.

The release numbers of aros-tools, aros-toolchains and ami-rust are fetched from
GitHub when the site is deployed. `src/data/releases.json` is only the fallback
for a failed request.

## Local development

Node.js 24 and Python 3.11 or newer are required.

```sh
npm ci --ignore-scripts
npm audit --audit-level=high
npm run check
npm run dev
```

`npm run check` is the local and CI source of truth. It performs Astro type
checking, a production build, output validation, publication-contract
validation (`vercel.json` must match the expected static contract).

## Deployment

Pull requests receive no credentials and run the complete dry-run gate. A push
to protected `main` uploads the verified `dist` handoff. A separate deployment
job enters the `site-publication` environment, receives exactly one secret,
`VERCEL_TOKEN`, installs the pinned Vercel CLI outside the lockfile and runs
`vercel pull`, `vercel build --prod` and `vercel deploy --prebuilt --prod`.
With an empty build and install command, `vercel build` publishes the verified
`dist` handoff unchanged. The job then compares the public page with
`dist/index.html`.

After every run the `report` job checks the result. A failed build or deployment
opens a GitHub issue assigned to the owner, further failures comment on it, and
the next successful deployment closes it.

The token must be scoped to the `metaneutrons` Vercel team. Do not merge a
deployment change until the protected environment and credential are present.

## License

Copyright © 2026 Fabian Schmieder. Licensed under
[GPL-3.0-or-later](LICENSE).
