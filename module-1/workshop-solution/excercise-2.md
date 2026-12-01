# 2. gyakorlat megoldása

1. Lépjünk be a sysadmin felhasználóként.
2. Adjuk ki a következő parancsokat (vigyázat: angol billentyűkiosztás van!)

```
sudo dpkg-reconfigure keyboard-configuration
```
	
Válasszuk ki a Hungarian kiosztást, a többi beállítást fogadjuk el
```
sudo setupcon
sudo dpkg-reconfigure console-setup
```

```
sudo nano /etc/passwd
```

Az első sort javítsuk át erre:

```
root:x:0:0:root:/root:/bin/bash
```
	
- CTRL-X-el mentsük el a fájlt
- ezután a sudo su átvált root felhasználói fiókra


Közvetlen root belépéshez kell jelszó:
passwd root

3. Fix IP cím beállítása root-ként:

```
HOME=/var/local/virl2/ /usr/local/bin/virl2-initial-setup.py --ipconfig
```

4. Telepítsük fel a tcpdump és a tshark csomagokat:

```
apt update
apt install tcpdump tshark -y
```
