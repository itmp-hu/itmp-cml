# Telepítendő szoftverek:

- VMWare Workstation Pro: 
https://www.techspot.com/downloads/189-vmware-workstation-for-windows.html

- Cisco Modeling Labs OVA (vagy saját telepítés), és refplat-20261113-frre-iso.zip letöltése
    - https://software.cisco.com/download/home/286193282/type/286326381/release/CML-Free
    - Dokumentáció: http://developer.cisco.com/docs/modeling-labs/cml-free/#installing-cml-free
    - Guide: https://developer.cisco.com/docs/modeling-labs/cml-installation-guide/
    - Beállítások:
        - a Virtual Network Editor-ban hozzunk létre két host-only típusú hálózatot: VMnet1 (192.168.11.0/24) és VMnet2 (192.168.22.0/24)
        - a virtuális gépben 4 GB RAM elegendő, 4 processzormag, plusz két hálózati kártya a két VMnet hálózathoz
        - az inicializálásnál engedélyezzük a Patty és az MCP komponenseket is

- Alpine Linux virtuális gépek
Google Drive-ról letölthetők: https://shorturl.at/KJ46k
- alpinebase.qcow2
- AlpineDocker.ova

- Python
https://www.python.org/downloads/windows/

- Terraform
Leírás: https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli
Letöltés: https://releases.hashicorp.com/terraform/1.17.2/terraform_1.17.2_windows_amd64.zip

- Claude Desktop
https://claude.com/download
Telepítsük fel, lépjünk be a fiókunkba, majd a Help / Troubleshooting /Enable developer mode... segítségével aktiváljuk a fejlesztő üzemmódot. Ezután meg kell jelennie a hamburgermenüben a Developer menüpontnak is. Egyelőre lépjünk ki az alkalmazásból.

- NodeJS
https://nodejs.org/en/download

- Terminál emulációs program
Putty: https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html
SuperPutty: https://sourceforge.net/projects/superputty.mirror/files/1.4.0.8/SuperPuttySetup-v1.4.0.8.msi/download

- VNC kliens
TightVNC: https://www.tightvnc.com/download/
Egyéb kliens (RealVNC, UltraVNC) is megfelelő.


# Segítség Windows 11 esetén

1. Windows-szolgáltatások kikapcsolása (optionalfeatures):
    - Hyper-V
    - Windows Hypervisor Platform
    - Virtual Machine Platform
    - Windows Sandbox
    - Local Group Policy / Computer Configuration / Administrative Templates / System / Device Guard beállításánál a Virtualization based security értékét disabledre kell állítani.
2. BCD beállítások módosítása (rendszergazdai CMD):
    - bcdedit /set "{current}" hypervisorlaunchtype off
    - bcdedit /set "{current}" vsmlaunchtype off
3. VBS kikapcsolása:
    - Windows Biztonság → Eszközbiztonság → Magelkülönítés.
    - Memóriaintegritás kikapcsolása.
4. Számítógép újraindítása.
5. Ellenőrzés PowerShellben:
    - Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
    - Elvárt eredmény: False.
6. VMware ellenőrzése:
    - Nested Virtualization engedélyezése a virtuális gép beállításaiban.
    - AMD-V/RVI támogatás ellenőrzése.

