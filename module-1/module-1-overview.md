# 1. modul - A Cisco Modeling Labs használata

## A Cisco Modeling Labs története, jellemzői

A **Cisco Modeling Labs (CML)** a Cisco hivatalos hálózatszimulációs és emulációs platformja. Lehetővé teszi a hálózati mérnökök, diákok és egyéb szakemberek számára, hogy valós Cisco operációs rendszerképek és virtuális eszközök használatával tervezzenek, konfiguráljanak, teszteljenek hálózatokat, és azok hibaelhárítását is el tudják végezni.

Míg a Packet Tracer szimulátor, a CML emulátor: szinte teljesen valós környezetben tudjuk futtatni a hálózati eszközöket. A CML fizikailag egy Ubuntu alapú Linux virtális gép, amiben futnak a hálózati eszközök, szintén virtuális gépként vagy konténerként.

- Elődje a VIRL (Virtual Internet Routing Lab) volt, ami 2014-ben jelent meg.

A CML 2020-ban váltotta le, és jelenleg a 2.10-es verziónál jár. Többféle kiadásban elérhető:

- Free: ingyenesen használható, maximum 5 csomópont működhet egyidejűleg
- Personal, Personal Plus: éves licenszdíj, 20 illetve 40 egyidejű csomópont
- Education: oktatási intézményeknek szánt, rugalmas licenszelésű verzió
- Enterpise: vállalati verzió, akár 300 csomópontig

## Telepítés, testreszabás

A CML használható minden elterjedt virtualizációs környezetben (VMware, KVM, Hyper-V). Elindítása után egy böngészőből tudjuk használni, illetve a Cockpit nevű, web alapú konfigurációs szoftver segítségével konfigurálni és monitorozni.

### 1. gyakorlat:
Importáljuk be a CML-t a VMware Workstation-be, és figyeljük meg a hardverbeállításokat! Indítsuk el, és csatlakozzunk az adminisztrációs, majd a konfigurációs felülethez! Tekintsük át az ebben található lehetőségeket!

- A CML VM-en belül részletesebb, haladó konfigurálásra nyílik lehetőség. 
- Ehhez a sysadmin felhasználóként tudunk bejelentkezni, viszont rendszergazdai parancsok kiadásához a sudo használatára van szükség. 
- A billentyűkiosztás és a betűtípus is megváltoztatható, adhatunk a gépnek más fix IP címet, illetve egyéb szoftverek is telepíthetők.

### 2. gyakorlat: 
Konfiguráljunk közvetlen rendszergazdai (root) elérést, majd állítsuk be a magyar billentyűzetet és a képernyőfontot! Állítsuk át a gép IP címét, és telepítsünk fel új szoftver(eke)t!

## A CML használatának alapjai

A rendszer kezelőfelülete a DASHBOARD, TOOLS és ADMIN szekciókra tagolódik. 
- A DASHBOARD alatt érhetjük el a laborokat, 
- a TOOLS alatt beállításokat és dokumentációkat találunk, 
- az ADMIN pedig a bejelentkezett felhasználó beállításait tartalmazza.

Labort importálhatunk, vagy mi hozhatunk létre. 

### 3. gyakorlat: 
Importáljuk be a **teszt1.yaml** fájl segítségével a TESZT1 labort! Indítsuk el az eszközöket, kérjünk konzol-hozzáférést! Ismerkedjünk a beállításokkal!
- Az eszközökre kattintva részletes beállításokhoz jutunk. 
- Be tudunk állítani erőforrásokat a futtatáshoz, indító ("Day-0") konfigurációt, illetve címkéket (Tags) is. Ezekkel pl. létrehozhatunk ún. Smart Annotation-öket ("okos jegyzet"): eszközök csoportjait tudjuk külön jelöléssel ellátni, pl. az egy AS-be tartozó routereket.

### 4. gyakorlat: az R1 és R2 router a központi telephelyen van, hozzunk létre ennek jelölésére egy Központ feliratú okos jegyzetet! Kapcsoljuk ki/be!

---

Az eszközök kezdeti konfigurációjának beállításához is ad a CML segítséget. Egyrészt az eszköz CONFIG fülén belül tudunk előre beállításokat tenni, illetve a LAB / Bootstrap lab menüponttal is tudunk generálni egy induló konfigurációt. Ez utóbbi akkor működik, ha előtte az eszközök konfigurációja üres (kiadtuk a Wipe utasítást az eszközökön, vagy a Wipe lab menüpontot használtuk), illetve a CONFIG fül alatt sincs konfiguráció. Ekkor a labor indításakor generálódik ez alapján a running-config.

### 5. gyakorlat: 

Adjunk meg előre beállításokat az eszközökön, majd töröljük azokat, és használjuk a Bootstrap lab lehetőséget! 

- Ha fontos az, hogy az egyes eszközök milyen sorrendben induljanak el, akkor használjuk a Node staging lehetőséget. A csomópontokhoz prioritást rendelhetünk a SETTINGS menüpont alatt, és addig nem indul el a kisebb prioritású eszköz, amíg van nála nagyobb értékű. A leállítás fordított sorrendben történik.

### 6. gyakorlat: 

Adjunk különböző prioritásokat az eszközöknek, és figyeljük meg az indulásukat és leállásukat! Használjuk a NODES menüpontot is!

---

Ha saját terminál-emulációs szoftvert (pl. PuTTY) szeretnénk használni a konzol és/vagy VNC kapcsolatokhoz, akkor a PATty szolgáltatást állítsuk be. Ennek segítségével a kontroller gép adott portjára csatlakozva el tudjuk érni a megfelelő kezelőfelületet. Lépései:

1. A kontroller gépen a /etc/default/patty.env fájlban tegyünk módosításokat: 
    POLL=5 
    -vnc 
    -serial: engedélyezzük
2. A Cockpit segítségével indítsuk újra a szolgáltatást: a Services menüben a virl2-patty szolgáltatást keressük (vagy a kontroller gépen adjuk ki a systemctl restart virl2-patty parancsot)
3. A kezelőfelületen az eszköz beállításainál helyezzünk el egy címkét (Tags):
    - CLI konzolhoz: serial:portszám
    - VNC grafikus konzolhoz: vnc:portszám
    
Megjegyzés: a portszámok 2000 és 7999 közé eshetnek, VNC-nél ajánlott 5900-tól indítani.
4. Telnet vagy VNC szoftver segítségével csatlakozzunk az adott portra. Jól jöhet a SuperPuTTY, Tabby vagy hasonló többablakos kliens használata.

### 7. gyakorlat: 
Konfiguráljuk be és próbáljuk ki a PATty használatát!

---

A laborokat konfigurációval együtt lementhetjük egy YAML fájlba, majd később más eszközön importálhatjuk. A LAB / Download Lab menüpont segítségével viszont csak a generált konfiguráció mentődik el, a saját beállításaink nem. Ehhez a NODES / EXTRACT CONFIG menüpontot kell használni, kijelölve azokat az eszközöket, amiknek le akarjuk menteni a konfigurációját.

### 8. gyakorlat: 
Adjunk meg néhány beállítást az eszközeinken, majd mentsük le a konfigurációval együtt a labort! Tesztelésül töröljük, majd importáljuk be újra a mentésből!

- A valós kapcsolatok jellemzőit (kisebb sávszélesség, nagyobb késleltetés, jitter és csomagvesztés) szintén szimulálhatjuk. Az eszközök közti összeköttetésre kattintva a Link Condition szekcióban állíthatjuk be ezeket. Itt ezen kívül forgalmi statisztikákat is láthatunk, és a kapcsolat megszakadását is modellezhetjük.

### 9. gyakorlat: 
Teszteljük a késleltetés és a csomagvesztés hatását pingeléssel!

