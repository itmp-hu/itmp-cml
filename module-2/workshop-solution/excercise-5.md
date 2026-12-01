# 5. gyakorlat megoldása

1. Importáljuk be az AlpineDocker gépet. A 2. és 3. hálózati kártyáját kössük rá a VMnet1 és VMnet2 host-only hálózatokra ugyanúgy, ahogy a CML virtuális gép két interfészét.

2. A gépre belépve (root/cisco) találunk egy build nevű könyvtárat, benne egy Dockerfile-t:

```bash
cd build
cat Dockerfile
```

3. Készítsük el a Docker image-et:

```bash
docker build -t pc .
```

Ellnőrizzük:

```bash
docker images
```

4. Indítsunk az 1-es konzolon egy konténert `pc1` néven, az előre definiált `lan1` nevű `macvlan` hálózatra csatlakoztatva, privilegizált módban:

```
docker run -it --rm --hostname pc1 --name pc1 --network lan1 --privileged pc
```

5. Lépjünk be és adjunk neki IP címet és átjárót:
```
ip address add 192.168.1.10/24 dev eth0
ip route del default
ip route add default via 192.168.1.1
```

6. Az előző két lépést ismételjük meg a 2-es konzolon belépve, létrehozva és konfigurálva a pc2-t.

7. A CML-ben helyezzünk el két External Connector-t a laborban, a LAN1 és LAN2 bridge-ekre csatlakoztatva.

8. Kössük össze egy őket egy router egy-egy portjával, konfiguráljuk be a routert és teszteljük a PC-kről egymás elérését.



