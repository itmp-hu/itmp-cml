# 2. gyakorlat megoldása

- Az image-et egy Linux gépen készítsük el. Ez lehet maga a CML kontroller is, 
ehhez a sysadmin felhasználót hozzá kell adni a docker csoporthoz:
```
mkdir sajat
cd sajat
nano Dockerfile
```

- másoljuk bele a mellékelt Dockerfile tartalmát
- mentsük el CTRL-X-el

```
docker build -t alpcml .
docker inspect alpcml | grep Id
docker save -o alpcml.tar alpcml:latest
```

A `/var/local/virl2/dropfolder` könyvtárba kell bemásolni a kész image-et, ekkor az IMAGE DEFINITIONS / MANAGE menüpontban REFRESH hatására meg kell jelennie.
