![SSH Icon](ssh_tool.jpg)
# SSH Tools

Zestaw skryptów Bash do zdalnej obsługi komputera z Linuxem przez SSH.

## Wymagania
- Komputer serwerowy z Linuxem (testowane na Debian/Ubuntu, skrypt `ssh_server.sh` używa `apt` i `systemctl`).
- Komputer kliencki z Linuxem.
- `openssh-server` na komputerze serwerowym (instaluje go `ssh_server.sh`).
- `sshpass` na komputerze klienckim: `sudo apt install sshpass`.
- Łączność SSH z komputera klienckiego do komputera serwerowego.

## Skrypty
- `ssh_server.sh` — uruchamia serwer SSH na komputerze i wyświetla jego lokalne adresy.
- `ssh_connect.sh` — sprawdza ustawienia w `ssh.cfg` i otwiera terminal SSH. Jeśli konfiguracji brakuje lub logowanie się nie powiedzie, prosi o dane połączenia.
- `ssh_dir.sh` — zapisuje zdalny katalog roboczy (`REMOTE_DIR`) w `ssh.cfg`.
- `ssh_send.sh` — wysyła plik z bieżącego katalogu na komputer serwera.
- `ssh_get.sh` — pobiera plik z komputera serwera do bieżącego katalogu.
- `ssh_run.sh` — uruchamia skrypt Bash znajdujący się w katalogu zdalnym.
- `ssh_set.sh` — dodaje katalog skryptów do `PATH` (w `~/.profile` i `~/.bashrc`) i otwiera nową powłokę Bash.

## Konfiguracja
1. Umieść skrypty klienta w jednym katalogu. Plik `ssh.cfg` będzie zapisywany obok nich.
2. Na komputerze pracującym jako serwer uruchom `ssh_server.sh`.
3. Na komputerze klienckim uruchom `ssh_connect.sh`. Przy braku poprawnego `ssh.cfg` skrypt poprosi o rodzaj połączenia (LAN/LTE), adres komputera serwera, nazwę użytkownika, port i hasło. Po udanym logowaniu zapisze dane w `ssh.cfg` i otworzy terminal SSH.
4. Ustaw katalog roboczy na komputerze serwerze:
       ssh_dir.sh /sciezka/do/katalogu

Alternatywnie możesz ręcznie skopiować `ssh.cfg.example` do `ssh.cfg` i uzupełnić wartości.

## Użycie
Wyślij plik z bieżącego katalogu na komputer serwera:
    ssh_send.sh plik.txt

Pobierz plik z katalogu zdalnego do bieżącego katalogu:
    ssh_get.sh plik.txt

Uruchom skrypt Bash znajdujący się w katalogu zdalnym:
    ssh_run.sh skrypt.sh

Dodaj katalog skryptów do `PATH`:
    ssh_set.sh

## Połączenie przez LAN i LTE
W sieci lokalnej użyj lokalnego adresu IP komputera pracującego jako serwer.

Połączenie przez LTE wymaga publicznego adresu IP lub nazwy DNS oraz przekierowania portu SSH w routerze na komputer serwera. `ssh_server.sh` nie konfiguruje routera. Jeśli operator stosuje CGNAT, bezpośrednie połączenie przychodzące może nie działać.

## Plik konfiguracyjny
`ssh.cfg` znajduje się obok skryptów klienta. Zawiera dane połączenia oraz, po użyciu `ssh_dir.sh`, ścieżkę `REMOTE_DIR`.

**Uwaga bezpieczeństwa:** hasło jest zapisywane w `ssh.cfg` jako zwykły tekst. Skrypty ustawiają dla tego pliku uprawnienia `600` (tylko właściciel). Plik jest wpisany w `.gitignore` i nie powinien trafiać do repozytorium. Nie publikuj go ani nie wysyłaj dalej.

Do publikacji w repozytorium używaj tylko `ssh.cfg.example`.

## Licencja
Projekt jest udostępniany na licencji MIT. Szczegóły znajdują się w pliku `LICENSE`.

## Kontakt
- Strona: https://husariagroup.com/
- GitHub: https://github.com/laptos-husariagroup/
