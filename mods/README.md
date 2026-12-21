# Mods

Put SPT **server mods** here (one folder per mod, as you would drop them into
`SPT_Runtime/user/mods/`), then rebuild the image:

```bash
docker compose build
```

The contents of this folder are copied to `/opt/spt/user/mods` inside the
image. On the first start with an empty `spt_user` volume Docker seeds the
volume with that content. If the volume already exists, copy new mods into the
running container instead:

```bash
docker cp ./mods/. spt-server:/opt/spt/user/mods/
docker restart spt-server
```

Mod contents (everything except this README) are git-ignored.
