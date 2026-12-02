# 2. gyakorlat megoldása

- Az image-et egy Linux gépen készítsük el. Ez lehet maga a CML kontroller is, 
ehhez a sysadmin felhasználót hozzá kell adni a docker csoporthoz:
```
adduser sysadmin docker
```
Ki- majd bejelentkezés után ellenőrizzük le:
```
sysadmin@cml-controller:~$ id
uid=1000(sysadmin) gid=1000(sysadmin) groups=1000(sysadmin),27(sudo),989(docker)
```
Ezután készítsük el az image-et:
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
```
az "sha256:" utáni kódra lesz szükségünk
```
docker save -o alpcml.tar alpcml:latest
```

Töltsük fel a kontroller gépre az alpcml.tar fájlt, és készítsük el a Node, majd
az Image definition-t. A Disk Hash értékhez másoljuk be a docker inspect által
megkapott kódot.
Ha a kontroller gépen belül dolgozunk, akkor feltöltés helyett csak át kell másolni
az alpcml.tar fájlt a megfelelő helyre, megfelelő jogosultságokkal:
```
sudo chown virl2:virl2 alpcml.tar
sudo chmod 644 alpcml.tar
sudo cp alpcml.tar /var/local/virl2/dropfolder
```
