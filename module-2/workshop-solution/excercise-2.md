# 2. gyakorlat megoldása

- A kontroller gépen elkészíthetjük az image-et:
```
mkdir sajat
cd sajat
nano Dockerfile
```

- másoljuk bele a mellékelt Dockerfile tartalmát
- mentsük el CTRL-X-el

```
nano entrypoint.sh
```

- másoljuk bele a mellékelt entrypoint.sh tartalmát
- mentsük el CTRL-X-el

```
docker build -t alpcml .
docker inspect alpcml | grep Id | cut -d: -f3
docker save -o alpcml.tar alpcml:latest
```

A `/var/local/virl2/dropfolder` könyvtárba kell bemásolni a kész image-et, ekkor az IMAGE DEFINITIONS / MANAGE menüpontban REFRESH hatására meg kell jelennie.
