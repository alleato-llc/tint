# site

The landing page: a static Astro site.

```bash
npm ci
npm run dev        # http://localhost:4321
npm run build      # writes dist/
```

It shares its framework, palette, structure and class names with the sibling sites
(`dorado`, `katydid`, `loblolly`). `global.css` carries their palette value for value; if
theirs changes, change it here too.

## The pictures

`gallery/` is a small program that draws each one with Tint and writes it to
`src/captures/`. The page shows the code beside it from the same file, between
`// snippet:` and `// end`. Run it after changing a widget or an example:

```bash
swift run --package-path site/gallery gallery site/src/captures    # from the top
```

## Deploying

A push to `main` that touches `site/` deploys it to <https://tint.alleato.dev>:
`.github/workflows/deploy-site.yml` runs `salpa deploy`, as set up in the root
`salpa.yaml`. The host is `projects/tint` in `nycjv321-infrastructure`.
