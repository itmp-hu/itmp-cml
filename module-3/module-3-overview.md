# 3. modul - A Cisco Modeling Labs használata

## Automatizációs lehetőségek a CML-ben

A CML olyan eszközöket is biztosít, amivel a modern hálózati technológiákat próbálhatjuk ki. 

- A rendszer biztosít egy **REST API**-t, amin keresztül gyakorlatilag minden fontosabb funkció elérhető a labor és benne eszközök létrehozásától kezdve a konfiguráláson át a leállításig. Ennek megkönnyítésére létezik egy virl2_client nevű Python függvénykönyvtár is.
- A **Terraform** egy nyílt forráskódú, a HashiCorp cég által létrehozott **Infrastructure as Code (IaC)** eszköz. Lehetővé teszi a felhőalapú és helyszíni IT-infrastruktúra definiálását, kiépítését és kezelését ember által olvasható, deklaratív konfigurációs fájlok használatával, manuális kattintgatás helyett. A CML biztosít egy ún. provider-t, aminek a segítségével a Terraform segítségével is felépíthetők a laborok.
- A CML 2.10-es verziójától kezdve pedig a mesterséges intelligencia is használható arra, hogy laborokat építsünk fel és konfiguráljunk, vagy éppen hibaelhárítást végezzünk. Egy ún. **MCP szerver** biztosít hozzáférést az AI (pl. a Claude) számára a rendszer belső funkcióihoz. 

## A virl2_client függvénycsomag használata

A CML szolgáltatásait egy REST API-n keresztül is elérhetjük. 

- Ennek leírása elérhető a `TOOLS / API Documentation` menüpont alól. 
A használat megkönnyítésére a Cisco a **virl2_client** Python függvénykönytárat biztosítja. 
- Ennek dokumentációja szintén elérhető a programból a `TOOLS / Client Library` menüpont alatt.

A kipróbáláshoz telepítsünk fel Powershell-ben egy Python virtuális környezetet és ebben dolgozzunk:

```bash
py -m venv cmlenv
.\cml-env\Scripts\Activate.ps1
pip install virl2_client
```

Az IDLE fejlesztőeszköz futtatása a gyors kipróbáláshoz:

```bash
python -m idlelib
```

Egyszerű példaprogram: 

```bash

from virl2_client import ClientLibrary
client = ClientLibrary("https://192.168.122.5", "admin", "Cisco123", ssl_verify=False)
lab = client.create_lab("labor-api")
r1conf='''
hostname r1
interface loopback 0
ip address 1.1.1.1 255.255.255.255
end
'''
r1 = lab.create_node("r1", "iol-xe", 0, 100, configuration=r1conf)
r2 = lab.create_node("r2", "iol-xe", 0, 300)
r1_e01 = r1.create_interface(slot=1)
r2_e02 = r2.create_interface(slot=2)
lab.create_link(r1_e01, r2_e02)
lab.start()

```

A program létrehozza adott néven a labort elhelyez benne két routert
létrehozza köztük a kapcsolatot az egyiken indító konfigurációt is beállít
végül elindítja a labort.

### 1. gyakorlat
Futtassuk a megadott példaprogramot, majd módosítsuk (pl. használjuk a soros porttal rendelkező routert PPP kapcsolathoz előkonfigurálva)!

Aki mélyebben szeretne foglalkozni a témával, a pyATS ajánlott:
- A pyATS (Python Automated Test System) a Cisco által létrehozott, Python-alapú automatizált tesztelési keretrendszer. 
- A Genie könyvtárral kiegészülve a pyATS képes a hálózati parancsok strukturálatlan kimeneteit feldolgozható, strukturált adatokká alakítani, valamint összehasonlítani a hálózat állapotait. 
- Használható változtatások előtti és utáni ellenőrzésre. 
- A pyATS a CML környezetben leginkább arra használható, hogy a laborokban futó eszközökön automatizált teszteket, állapot-ellenőrzéseket és hibakeresést végezzünk. Egy felépített CML-topológiában gyorsan ellenőrizhető, hogy az OSPF/BGP szomszédságok létrejöttek-e, a routing táblában ott vannak-e a várt útvonalak, az interfészek up/up állapotúak-e stb.

## A Terraform használata

A Terraform segítségével is létrehozhatunk automatizált módon laborokat. Ez egy Infrastructure as Code (IaC) szoftver, ami egy módszer a teljes infrastruktúra kiépítésére és menedzselésére. Ezzel sokkal gyorsabban, olcsóbban és hibamentesen építhetők ki teljes környezetek pl. a felhőben.
A Terraform ún. provider-ek (szolgáltatók) segítségével kommunikál sokféle platform és környezet API-jával:

![Terraform](../assets/terraform.png)

A Terraform kódja jellemzően több .tf kiterjesztésű fájlban található. Ezek a fájlok írják le a kialakítandó infrastruktúrát HashiCorp Configuration Language (HCL) nyelven. A program futáskor ezeket elemezve kialakít egy végrehajtási tervet, ami alapján végrehajtja a szükséges teendőket. Négy ú.n. stage (fokozat) jellemzi:

- **Init**: inicializálja a rendszert, pl. letölti a szükséges provider(eke)t
- **Plan**: megvizsgálja a `.tf` fájlokat, és ad egy áttekintést, tervet arról, mit fog csinálni
- **Apply**: megvalósítja a cselekvési tervet
- **Destroy**: letörli az infrastruktúrát.

Az állapotfájl (`state file`, alapértelmezés szerint `terraform.tfstate` néven) egy JSON formátumú adatbázis, amely a konfigurációs fájlokban (`.tf`) deklarált erőforrásokat a valós világban kiépített tényleges infrastruktúra-objektumokhoz rendeli.

A Terraform provider-ek erőforrásokat (állapottal rendelkező elemeket) és adatforrásokat (állapot nélküli, csak olvasható adatokat) kínálnak fel. A CML2 terminológiájában példaként említhetők: 
- **Erőforrások**: laborok, csomópontok, kapcsolatok 
- **Adatforrások**: laborok, csomópontok és kapcsolatok, valamint a rendelkezésre álló csomópont- és lemezképdefiníciók, a külső csatlakozókhoz rendelkezésre álló bridge-ek, továbbá a felhasználói listák és csoportok stb. 

A szoftver többféleképpen is telepíthető, a Hashicorp oldalán található leírás alapján:
https://developer.hashicorp.com/terraform/install

Telepítés után a parancssorban kiadva a terraform parancsot, kapnunk kell egy rövid súgót. Ezután egy külön mappában elkezdhetjük a konfigurációt a main.tf fájl létrehozásával és megfelelő kitöltésével.

A CML provider dokumentációja a https://registry.terraform.io/providers/CiscoDevNet/cml2/latest/docs
weboldalon érhető el.

### Konkrét példa

Elsőként meg kell adjuk a kívánt provider-t:
```bash
terraform {
  required_providers {
    cml2 = {
      source  = "registry.terraform.io/ciscodevnet/cml2"
    }
  }
}
```

Mentve a fájlt, inicializáljuk a környezetet:
```
terraform init
Initializing the backend...

Initializing provider plugins...
- Finding latest version of ciscodevnet/cml2...
- Installing ciscodevnet/cml2 v0.10.2...
- Installed ciscodevnet/cml2 v0.10.2 (self-signed, key ID A97E6292972408AB)
...

```
Ezután következnek kapcsolódáshoz szükséges adatok a main.tf fájlba:

```
provider "cml2" {
  address     = "https://192.168.122.5"
  username    = "admin"
  password    = "Cisco123"
  skip_verify = true
} 
```

**Biztonsági megjegyzés:** a jelszót érdemes változóba vagy környezeti változóba helyezni, nem közvetlenül a konfigurációba írni.

Innentől kétféle módon folytathatjuk: 
- import módban, 
- definíció módban. 

Az első esetben importálhatunk egy meglévő YAML topológiafájlt Terraform életciklus-erőforrásként. 

A definíció mód egy laborerőforrás definiálásával kezdődik, majd hozzáadja a csomópont- és kapcsolaterőforrásokat. Ebben a módban csak erőforrások jönnek létre. Ha a futásidejű állapotot szeretnénk szabályozni (pl. a labor indítása/leállítása/törlése), akkor ezeket az elemeket egy életciklus-erőforráshoz kell kapcsolnunk.

A következő blokkban létrehozzuk a labort, mint erőforrást:
```
resource "cml2_lab" "mylab" {
  title       = "lab-terraform"
  description = "this was made by Terraform"
}
```

Következnek a labort alkotó erőforrások definíciói, először egy External Connector:

```
resource "cml2_node" "ext" {
  lab_id         = cml2_lab.mylab.id
  nodedefinition = "external_connector"
  label          = "Internet"
  configuration  = "bridge0"
  x = 200
  y = 150
}
```

Ezután egy PC, majd egy router létrehozása következik:
```
resource "cml2_node" "pc1" {
  lab_id         = cml2_lab.mylab.id
  label          = "PC1"
  nodedefinition = "alpine"
  x = 250
  y = 150
}
```

```
resource "cml2_node" "r1" {
  lab_id         = cml2_lab.mylab.id
  label          = "R1"
  nodedefinition = "iol-xe-serial-4eth"
  x = 250
  y = 300
}
```

Az eszközök közti kapcsolatok definiálásával folytatjuk:
```
resource "cml2_link" "l1" {
  lab_id = cml2_lab.mylab.id
  node_a = cml2_node.ext.id
  node_b = cml2_node.r1.id
} 
resource "cml2_link" "l2" {
  lab_id = cml2_lab.mylab.id
  node_a = cml2_node.pc1.id
  node_b = cml2_node.r1.id
}
```
**Megjegyzés**: ekkor az első szabad interfészeket csatlakoztatja a rendszer.

Végül pedig az életciklus-erőforrás definiálásával kapcsoljuk össze az elemeket. Ennek a speciális erőforrásnak az a feladata, hogy összefogja a labor elemeit, és vezérelje a labor futási állapotát:

```
resource "cml2_lifecycle" "indit" {
  lab_id = cml2_lab.mylab.id
  state = "STARTED"
  depends_on = [
    cml2_node.ext,
    cml2_node.r1,
    cml2_node.pc1,
    cml2_link.l1,
    cml2_link.l2
  ]
} 
```

Ezen a ponton kiadhatjuk a `terraform plan` parancsot. Ez végignézi a konfigurációt, és kiírja, mit hajtana végre. Ha megfelel, a végrehajtást a `terraform apply` paranccsal indíthatjuk, a labor törlése pedig a `terraform destroy` paranccsal történik. 

Ezeknél megadható az `-auto-approve` opció, ekkor megerősítés kérése nélkül végrehajtódik a művelet.
A Terraform-ban is megadhatjuk, hogy a kapcsolatok melyik interfészeken jöjjenek létre, illetve létrehozhatunk indító konfigurációt az eszközökön. Adott interfészbe való csatlakozást (az automatikus helyett) a link erőforrás-definíciója alatt tudunk kérni, a *slot_x = n* opcióval, például az r1 router Eth0/3-as portjába:
```
…
node_b = cml2_node.r1.id
slot_b = 3
…
```

Az indító konfiguráció felküldéséhez pedig a Terraform beépített EOT változóját használhatjuk:
```
...
nodedefinition = "iol-xe-serial-eth"
configuration = <<-EOT
  hostname r1
  username admin privilege 15 secret cisco
  end
EOT
...
```
A `configuration = file("filenév")` formában megadva fájlból olvassa be a konfigurációt.

### 2. gyakorlat

Használjuk a mellékelt `main.tf` fájlt a tesztlabor létrehozására, teszteljük, majd töröljük le! Ezután módosítsuk, hogy adott interfész-kapcsolatokkal és adott konfigurációval jöjjön létre a labor!

## MI használata a CML-ben

A CML tartalmaz egy MCP szervert is (amit már telepítéskor engedélyezhetünk, később pedig a Cockpit segítségével). 

Az `MCP (Model Context Protocol)` egy nyílt szabványú protokoll, amelyet arra terveztek, hogy a mesterséges intelligencia (MI) alapú asszisztensek (pl. Claude Desktop, LM Studio) biztonságosan és szabványos módon kapcsolódhassanak külső adatokhoz, eszközökhöz és szolgáltatásokhoz. 

Az MCP szerver maga az a háttérszolgáltatás, amely közvetítőként működik az MI-kliens és egy adott szoftver vagy platform között: fogadja az MI természetes nyelven megfogalmazott szándékait, lefordítja azokat a célalkalmazás által értelmezhető parancsokra, majd a kapott eredményeket visszaküldi az MI-nek.

A CML a 2.10-es verziótól kezdődően natívan (vagy nyílt forráskódú kiegészítőként) támogatja az MCP szervert, amellyel a hálózati szimulációk és laborok építése teljesen átalakul: a programmal történő beszélgetéssel hozhatunk létre laborokat, bennük működő hálózatokkal. Használhatjuk hibakeresésre és -elhárításra is.

A beállítás lépései:

- Ellenőrizzük a Cockpit segítségével, hogy a kontroller gépen fut-e a `virl2-mcp-server` szolgáltatás
- A későbbi beállításokhoz szükségesek a hitelesítési adataink BASE64 kódolt formában. Használjuk a kontroller gépet (Cockpit : Terminal), ahol adjuk ki az `echo -n "cmlusernév:cmljelszó"  | base64` parancsot, és a kapott sztringet jegyezzük fel
- A TOOLS / MCP Clients menüpont alatt a rendszer generál egy JSON kódot, amit fel tudunk használni a Claude Desktop konfigurálásához. A `CML_AUTH_HEADER` változóba tegyük be az előbbi sztringet, és egészítsük ki a `"NODE_TLS_REJECT_UNAUTHORIZED" = "0"` kulcs-értékpárral az env objektumot, hogy ne ellenőrizze a rendszer önaláírt tanúsítványát. Mentsük el a JSON kódot!
- Telepítsük fel a NodeJS-t , és ellenőrizzük a parancssorban, hogy az `npx` parancs elérhető-e.

- A Claude Desktop-ot elindítva keressük meg a `claude_desktop_config.json` nevű konfigurációs fájlját (*Developer / Open App Config File*), és szerkesszük bele az előbbi JSON adatokat a fájl elejére, ügyelve a szintaktikára, majd lépjünk ki a programból.
- Az MI-kliens újraindítása után ellenőrizzük, hogy az MCP szerver elindult-e (*File / Settings / Desktop App /Extensions / Manage*), és teszteljük a működést néhány prompttal, pl:

```
"Listázd ki a CML kontroller gépen található laborokat!"
"Hozz létre egy új labort OSPFLAB néven!"
"Helyezz el 2 IOL típusú routert, kösd össze őket az Eth0/0 portjaikon keresztül és állíts be rajtuk IP címeket a 10.0.0.0/28 hálózatból!"
```

Bizonyos műveletekhez az AI megerősítést kér.

### 3. gyakorlat
Konfiguráljuk be a Claude Desktop-ot a CML-hez, és teszteljük az MI működését! 

**Megjegyzés**: az ingyenes kreditek gyorsan elfogyhatnak, ne adjunk ki bonyolult feladatokat!
