# A Cisco Modeling Labs használata

## Saját image és node használata

A CML beépített eszközein túl saját készítésű virtuális gépeket és konténereket is használhatunk. Ehhez saját image (képfájl) és node (csomópont) definíciókat kell készítenünk.

A csomópont-definíciók leírják, hogy egy laborbeli berendezés milyen típusú virtuális eszköz – azaz milyen virtualizációs követelményei és beállításai vannak. A képfájl-definíciók pedig egy virtuális gép képfájlját társítják egy csomópont-definícióhoz, így a CML tudja, melyik lemezképet kell elindítania az adott eszközhöz. A TOOLS menü Node and Image Definitions menüpontja kezeli ezeket a képfájl-csomópont társításokat.

Első lépésként a saját VM lemezképfájlt fel kell töltenünk a kontroller gépre. Válasszuk ki a Node and Image Definitions menüpont IMAGE DEFINITIONS fülét, majd a MANAGE gombra kattinsunk. Töltsük fel a fájlt, ami KVM virtuális gép esetén QCOW2, Docker konténer esetén pedig .tar vagy .tar.gz formátumú kell hogy legyen.

**Tipp:** a QCOW2 fájl méretét csökkenthetjük a következő paranccsal:

`qemu-img convert -p -O QCOW2 eredeti.qcow2 uj.qcow2`

Ekkor a diszken tárolt adatok valójában elfoglalt méretére csökken a lemezkép mérete.

Második lépésben készítsük el a csomópont-definíciót. Töltsük ki a kötelező adatokat, de még ne kattintsunk a CREATE NEW IMAGE DEFINITION gombra!

Amint elmentettük a beállításokat, térjünk vissza a General fülre, és ott hozzunk létre egy új képfájl-definíciót.

Az Add Nodes menüpontban meg kell jelennie az új eszköznek. Ha teszteltük a működését és az megfelelő, akkor mind az image, mind a node definícióját írásvédetté tehetjük a véletlen módosítások ellen.

A CML alapértelmezett eszközikonja helyett saját ikont is beállíthatunk. A Node Definition Editor-ban keressük meg a User Interface szekciót, az Icon lenyílóban válasszuk a custom lehetőséget, majd töltsük fel a megfelelő méretű és formátumú képfájlt.

Ikonokat letölthetünk a Cisco hivatalos oldaláról:
https://www.cisco.com/c/en/us/about/brand-center/network-topology-icons.html

### 1. gyakorlat
Állítsuk be a mellékelt Alpine Linux képfájlt saját eszközként, majd rendeljünk hozzá egyedi ikont is!

---

Ha Docker konténert szeretnénk használni, annak előkészítése összetettebb, lépései:

1. Dockerfile elkészítése
2. Image elkészítése (build)
3. Image lementése `.tar` vagy `.tar.gz` formátumú fájlba
4. Az image SHA kivonatának kinyerése a **`docker inspect`** paranccsal
5. Imagefájl feltöltése a kontroller gépre
   A `Node definition` elkészítése, amin belül `Configuration Provisioning` is szükséges két fájllal:

config.json:
```json
{
  "docker": {
    "image": "alpcml:latest",
    "mounts": [
      "type=bind,source=cfg/boot.sh,target=/boot.sh"
    ]
  },
  "shell": "/bin/bash",
  "day0cmd": [ "/bin/bash", "/boot.sh" ],
  "busybox": true
}
```
boot.sh:
```bash
# Esetleges előkészítő parancsok
echo "READY" >/dev/console
exit 0
```

6. Image Definition elkészítése.

### 2. gyakorlat: 
Készítsünk saját Docker image-et Dockerfile-ból, és vegyük fel a csomópontok közé!

## Az 5 csomópontos korlát leküzdése

A CML Free verziójában a 2.10-es verzióig egyidejűleg csak 5 eszköz működhetett, ebbe beleszámítottak a végponti eszközök is. A legújabb 2.11-es verzióban ez úgy módosult, hogy az 5 hálózati eszköz mellett 5 ú.n. auxiliary (külső) eszköz is indítható, tehát pl. a Desktop, a Server vagy a Wireless Client.

Két csomópont-típusból viszont korlátlan számút használhatunk, ezek az Unmanaged Switch és az External Connector. Ez utóbbi segítségével a CML-ben futó VM-eket összeköthetjük a külvilággal: más, a gazdagépen futó VM-ekkel/konténerekkel, vagy a hoszt hálózati kártyáján keresztül a fizikai hálózattal.

Az External Connector -nak alapkiépítésben két típusa van: NAT és Bridge. Mindkét esetben egy Linux bridge-en (ami tulajdonképpen egy virtuális switch) keresztül csatlakoztathatjuk a CML-ben futó eszközöket, amiket a Cockpit Networking menüpontjában konfigurálhatunk. A virbr0 eszközön keresztül címfordítással, a bridge0 eszközön keresztül pedig közvetlenül csatlakozhatunk a gazdagép egy hálózati interfészére. 

**Megjegyzés:** a bridge-eknek nem adhatunk tetszőleges nevet!

### 3. gyakorlat: 
Vizsgáljuk meg a kontroller gép hálózati kártya-beállításait a VMWare-ben, illetve a Cockpit-en belül, majd kössük össze az egyik CML routert egy External Connector-on keresztül az internettel!

---

A két beépített bridge-en kívül továbbiakat is létrehozhatunk, és ezekre a hoszt gépen futó virtuális gépeket vagy konténereket csatlakoztathatunk. Így a CML-ben csak a hálózati eszközöknek kell futnia, ami lehetővé teszi nagyobb topológiák kialakítását.
Első lépésként a kontroller gépbe további hálózati kártyákat kell tennünk, majd ezeket egy-egy új bridge-be csatlakoztatni. Az adminisztrációs felületen belül a TOOLS / System Administration / External Connectors menüben beszédes(ebb) neveket adhatunk nekik, illetve megadhatjuk a következő két beállítást:
- **Snooped**: amikor engedélyezve van, a CML kontroller figyeli a hídon áthaladó forgalmat (például ARP kéréseket vagy IP csomagokat), hogy azonosítani tudja a szimulált laborbeli eszközökhöz tartozó IP-címeket. Külső hálózati kapcsolódási vagy elérési problémák (pl. ha a külső hálózatról nem érik el a CML-eszközöket) esetén a hibaelhárítási javaslatok gyakran az opció kikapcsolását ajánlják.
- **Protected**: blokkolja a bridge-en az IPv4, IPv6 és ARP kivételével az összes többi forgalmat.
Védelmi célú beállítás: egyes laborcsomópont-konfigurációk egyébként problémás 2. rétegbeli forgalmat küldhetnek a bridge-en keresztül csatlakoztatott fizikai hálózati szegmensbe.

### 4. gyakorlat: 
Tegyük be a két hálózati kártyát a kontroller gépben egy-egy bridge-be! Nevezzük el ezeket LAN1 és LAN2 névre, majd csatlakoztassunk hozzájuk egy-egy külső virtuális gépet!

A teljes értékű virtuális gép helyett sokszor elegendő egy konténer használata a topológiában, főleg az erőforrásokkal való spórolás miatt. Több megoldás is lehetséges erre, talán a legegyszerűbb a következő:
Készítsünk egy kis erőforrásigényű virtuális gépet, több virtuális hálózati kártyával.

- Telepítsük fel ebbe a Docker-t, hozzunk létre `macvlan` típusú hálózatokat.
- Készítsünk el egy bázis Docker image-et.
- Indítsunk ebből konténereket a megfelelő hálózatokra csatlakoztatva.
Ekkor az adott konténer csatlakoztatható a kontroller gép egy adott hálózati hídjához, rajta keresztül pedig egy CML-ben futó hálózati berendezéshez.

### 5. gyakorlat:

Készítsünk el az AlpineDocker virtuális gépen belül a fentiek alapján egy alap képfájlt, amiből indítható olyan konténer, amivel alapvető hálózati programok (ping, traceroute, telnet) futtathatók. Kössük össze a CML-beli hálózati eszközzel!



