<p align="center">
  <img src="assets/icon.svg" width="128" height="128" alt="Ikona FastQR">
</p>

<h1 align="center">FastQR</h1>

<p align="center">
  <b>Kody QR pod skrótem klawiszowym na macOS i Windows.</b><br>
  Tekst lub link ze schowka zamienia się w kod QR, a drugi skrót odczytuje kod z ekranu.
</p>

<p align="center">
  <a href="https://github.com/SmileyyPK/FastQR/releases/latest"><img src="https://img.shields.io/github/v/release/SmileyyPK/FastQR?label=wydanie&color=ff2a3d" alt="Najnowsze wydanie"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-111?logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows&logoColor=white" alt="Windows 10 i 11">
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/Apple%20Silicon%20%2B%20Intel-uniwersalna-333" alt="Apple Silicon i Intel">
  <img src="https://img.shields.io/badge/internet-niepotrzebny-2ea043" alt="Działa offline">
  <a href="https://github.com/SmileyyPK/FastQR/actions/workflows/tests.yml"><img src="https://github.com/SmileyyPK/FastQR/actions/workflows/tests.yml/badge.svg" alt="Testy"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licencja-MIT-blue" alt="Licencja MIT"></a>
</p>

<p align="center">
  <a href="https://smileyypk.github.io/"><b>smileyypk.github.io</b></a> · wszystkie moje aplikacje w jednym miejscu<br>
  <sub>Dawniej „QR w sekundę”.</sub>
</p>

---

## W skrócie

| macOS | Windows | Co się dzieje |
|:---:|:---:|---|
| **⌃⌥Q** | **Ctrl+Alt+Q** | Tekst lub link ze schowka **od razu** staje się kodem QR w okienku na środku ekranu. Możesz go skopiować jako obrazek albo zapisać jako PNG. |
| **⌃⌥S** | **Ctrl+Alt+W** | Aplikacja **szuka kodu QR na ekranie** i go odczytuje. Tekst trafia do schowka, a link otworzysz jednym kliknięciem. |

Na Macu aplikacja mieszka w pasku menu, a na Windowsie w zasobniku obok zegara. Kody tworzy
i odczytuje bez internetu i nie zbiera żadnych danych. Obie wersje wyglądają i działają tak samo; różnice
są opisane w sekcji [Wersja na Windows](#-wersja-na-windows).

## Spis treści

- [Funkcje](#funkcje)
- [Pobierz](#-pobierz)
- [Pierwsze uruchomienie](#pierwsze-uruchomienie)
- [Wersja na Windows](#-wersja-na-windows)
- [Jak używać](#jak-używać)
  - [Tworzenie kodu ze schowka](#tworzenie-kodu-ze-schowka)
  - [Skanowanie kodu z ekranu](#skanowanie-kodu-z-ekranu)
  - [Menu w pasku menu](#menu-w-pasku-menu)
- [Skróty klawiszowe](#skróty-klawiszowe)
- [Ustawienia](#ustawienia)
- [Ile tekstu mieści kod QR](#ile-tekstu-mieści-kod-qr)
- [Prywatność i bezpieczeństwo](#prywatność-i-bezpieczeństwo)
- [Rozwiązywanie problemów](#rozwiązywanie-problemów)
- [Budowanie ze źródeł](#budowanie-ze-źródeł)
- [Jak to działa (architektura)](#jak-to-działa-architektura)
- [Wydawanie nowej wersji](#wydawanie-nowej-wersji)
- [Odinstalowanie](#odinstalowanie)
- [Licencja](#licencja)

## Funkcje

**Tworzenie kodów**

- ⚡ **Jeden skrót, gotowy kod.** Kopiujesz link, naciskasz ⌃⌥Q i kod jest na ekranie.
- ✏️ **Edycja na żywo.** Tekst możesz poprawić w okienku, a kod zmienia się przy każdej literze.
- ⌨️ **Kod z wpisanego tekstu.** Gdy w schowku nic nie ma, wpisujesz tekst od razu w okienku.
- 📋 **Kopiuj obraz.** PNG ok. 1000 × 1000 px z ostrymi krawędziami (bez rozmycia), gotowy do wklejenia
  w Wiadomościach, Mailu, Keynote, Canvie czy Wordzie.
- 💾 **Zapisz PNG…** w wybranym folderze.
- 🖱️ **Przeciągnij i upuść.** Kod przeciągnięty do Findera, Maila albo czatu staje się plikiem `kod-qr.png`.
- 🇵🇱 **Polskie znaki i emoji** działają (kod zapisuje tekst w UTF-8).
- 🛡️ **Korekcja błędów do wyboru** (L, M, Q, H), żeby kod dało się odczytać nawet częściowo zasłonięty.

**Skanowanie kodów**

- 🔍 **Cały ekran naraz.** Znajduje kody na wszystkich monitorach, w pełnej rozdzielczości.
- 🔬 **Także małe kody.** Na dużych ekranach (np. 5K) szuka dodatkowo w czterech częściach ekranu.
- 🧾 **Kilka kodów naraz.** Pokazuje wszystkie, bez powtórzeń, od góry ekranu.
- 🧠 **Rozpoznaje zawartość:** link, e-mail, telefon, sieć Wi-Fi albo zwykły tekst.
- 📶 **Wi-Fi:** pokazuje nazwę sieci, hasło i zabezpieczenia; hasło kopiujesz osobnym przyciskiem.
- 📋 **Automatyczne kopiowanie.** Gdy na ekranie jest jeden kod, jego tekst od razu trafia do schowka.

**Wygoda**

- 🪟 **Okienko jak Spotlight.** Nie zabiera fokusu aplikacji, w której pracujesz. Esc albo klik obok je zamyka.
- 🎛️ **Własne skróty**, nagrywane jednym naciśnięciem.
- 🚀 **Uruchamianie przy logowaniu** jednym przełącznikiem.
- 🔔 **Powiadomienie o aktualizacji.** Przy starcie i raz na dobę sprawdza na GitHubie, czy jest nowa wersja,
  i pokazuje okienko z przyciskiem **Pobierz**. Ręcznie: **Sprawdź aktualizacje…** w menu.
- 🌑 **Czarno-czerwony wygląd** jak na stronie [smileyypk.github.io](https://smileyypk.github.io).

## 📥 Pobierz

Gotowa aplikacja (bez instalowania Xcode) jest w [Releases](https://github.com/SmileyyPK/FastQR/releases/latest)
i na stronie [smileyypk.github.io](https://smileyypk.github.io):

| System | Plik |
|---|---|
| macOS 14 Sonoma lub nowszy (Apple Silicon i Intel) | [FastQR-macOS.zip](https://github.com/SmileyyPK/FastQR/releases/latest/download/FastQR-macOS.zip) |
| Windows 10 i 11 (64-bit) | [FastQR-Windows.exe](https://github.com/SmileyyPK/FastQR/releases/latest/download/FastQR-Windows.exe) |

**macOS:**

1. Pobierz i rozpakuj `FastQR-macOS.zip`.
2. Przeciągnij `FastQR.app` do folderu **Aplikacje**.
3. Uruchom aplikację (patrz niżej, co zrobić przy pierwszym uruchomieniu).

**Windows:** pobierz `FastQR-Windows.exe` i uruchom. To jeden plik, bez instalatora. Możesz go
przenieść w dowolne miejsce, np. do `Dokumenty\Programy`, a w Ustawieniach włączyć uruchamianie
przy starcie Windowsa.

## Pierwsze uruchomienie

Na Macu (Windows: patrz [Wersja na Windows](#-wersja-na-windows)):

1. **Ostrzeżenie macOS.** Aplikacja nie jest podpisana płatnym certyfikatem Apple, więc za pierwszym
   razem macOS jej nie otworzy. Wejdź w **Ustawienia systemowe → Prywatność i ochrona**, przewiń w dół
   i kliknij **Otwórz mimo to**.
2. **Powitanie.** Na środku ekranu pojawi się okienko z dwoma skrótami. W pasku menu, przy zegarze,
   zobaczysz ikonę kodu QR.
3. **Zgoda na nagrywanie ekranu** (tylko do skanowania). Przy pierwszym ⌃⌥S macOS zapyta o zgodę,
   a aplikacja pokaże przycisk **Otwórz Ustawienia**, który prowadzi prosto do właściwej listy:
   **Prywatność i ochrona → Nagrywanie ekranu i dźwięku z systemu**. Włącz tam **FastQR**,
   a potem kliknij **Uruchom ponownie** w okienku aplikacji. macOS widzi nową zgodę dopiero po
   ponownym uruchomieniu.

> Tworzenie kodów ze schowka (⌃⌥Q) działa od razu i nie wymaga żadnych zgód.

## 🪟 Wersja na Windows

Ta sama aplikacja, napisana w Pythonie (folder [`windows/`](windows)), z tym samym wyglądem,
okienkami i Ustawieniami co na Macu.

**Pierwsze uruchomienie.** Program nie jest podpisany płatnym certyfikatem, więc Windows może pokazać
niebieskie okno **„System Windows ochronił ten komputer”**. Kliknij **Więcej informacji → Uruchom mimo to**.
Potem pojawi się powitanie, a ikona FastQR trafi do zasobnika obok zegara (czasem schowana pod strzałką **^**;
możesz ją przeciągnąć na pasek, żeby była zawsze widoczna).

| Akcja | Skrót | Gdzie |
|---|---|---|
| Kod QR ze schowka | **Ctrl+Alt+Q** | wszędzie |
| Skanuj ekran | **Ctrl+Alt+W** | wszędzie |
| Zamknij okienko | **Esc** | w okienku |

**Dlaczego Ctrl+Alt+W, a nie S jak na Macu?** Na polskiej klawiaturze Ctrl+Alt działa jak prawy Alt,
więc Ctrl+Alt+S wpisuje „ś”. Skrót na tej literze zabrałby Ci polski znak. Z tego samego powodu
przy nagrywaniu skrótu FastQR odrzuca Ctrl+Alt + A, C, E, L, N, O, S, X, Z i podpowiada, co zrobić.

**Czym się różni od wersji na Maca:**

| | macOS | Windows |
|---|---|---|
| Gdzie jest ikona | pasek menu | zasobnik systemowy (obok zegara) |
| Zgoda na zrzut ekranu | trzeba włączyć w Ustawieniach systemowych | niepotrzebna |
| Przeciąganie kodu do innej aplikacji | ✓ | – (zostaje „Kopiuj obraz” i „Zapisz PNG…”) |
| Odczyt kodów | Vision (Apple) | [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) |
| Autostart | Elementy logowania | klucz `Run` w rejestrze użytkownika |
| Ustawienia | `UserDefaults` | `%APPDATA%\FastQR\settings.json` |

Skopiowany kod trafia do schowka jednocześnie jako obrazek (Paint, Word, komunikatory) i jako PNG
(przeglądarki), więc wkleisz go praktycznie wszędzie. Można uruchomić tylko jedną kopię programu naraz.

## Jak używać

### Tworzenie kodu ze schowka

1. Skopiuj tekst albo link (⌘C), np. adres strony z przeglądarki.
2. Naciśnij **⌃⌥Q**.
3. Na środku ekranu pojawi się okienko z kodem. Pod kodem jest pole z tekstem, a pod nim informacja,
   co jest w kodzie, np. `Link · 28 znaków · korekcja M`.
4. Wybierz, co dalej:

| Akcja | Co robi |
|---|---|
| **Kopiuj obraz** | Kopiuje kod do schowka jako PNG (i TIFF dla starszych aplikacji). Wklejasz go ⌘V. |
| **Zapisz PNG…** | Otwiera okno zapisu, domyślna nazwa to `kod-qr.png`. |
| **Przeciągnięcie kodu** | Upuszcza plik `kod-qr.png` tam, gdzie go puścisz. |
| **Edycja tekstu** | Kod zmienia się na bieżąco. |
| **Esc / klik obok / ✕** | Zamyka okienko. |

Uwaga: **Kopiuj obraz** zastępuje zawartość schowka obrazkiem kodu.

Co, jeśli…

- **w schowku nie ma tekstu** (np. jest tam obrazek albo plik)? Okienko otworzy się z pustym polem
  i podpowiedzią, żeby wpisać tekst.
- **tekst jest za długi?** Zamiast kodu zobaczysz komunikat, ile bajtów ma tekst i ile się mieści.
  Skróć tekst albo wybierz niższą korekcję w Ustawieniach (patrz [Ile tekstu mieści kod QR](#ile-tekstu-mieści-kod-qr)).
- **w schowku jest plik z Findera?** Ścieżka do pliku nie jest zamieniana w kod, bo na innym
  urządzeniu i tak nic by nie dała.

Spacje i nowe linie na początku i na końcu skopiowanego tekstu są usuwane.

### Skanowanie kodu z ekranu

1. Niech kod QR będzie widoczny na ekranie: na stronie, w PDF-ie, na zdjęciu, w wiadomości,
   na prezentacji albo w aplikacji.
2. Naciśnij **⌃⌥S**.
3. Okienko pokaże wszystkie znalezione kody. Gdy jest dokładnie jeden, jego tekst jest już w schowku
   (napis **Skopiowano do schowka ✓**).

Co aplikacja rozpoznaje i jakie daje przyciski:

| Rodzaj | Przykład zawartości | Przyciski |
|---|---|---|
| **Link** | `https://github.com/SmileyyPK` | **Otwórz link**, **Kopiuj** |
| **E-mail** | `mailto:ktos@example.com?subject=Hej` | **Napisz e-mail**, **Kopiuj** |
| **Telefon** | `tel:+48123456789` | **Zadzwoń**, **Kopiuj** |
| **Wi-Fi** | `WIFI:S:Dom;T:WPA;P:tajne123;;` | **Kopiuj hasło**, **Kopiuj całość** |
| **Tekst** | wszystko inne | **Kopiuj** |

- Dla Wi-Fi okienko pokazuje **sieć**, **hasło**, rodzaj **zabezpieczeń** i informację, czy sieć jest ukryta.
- Tekst w okienku możesz też zaznaczyć myszką i skopiować tylko fragment.
- Gdy kodu nie ma, zobaczysz podpowiedź i przycisk **Skanuj ponownie**.
- Aplikacja odczytuje kody **QR** i **Micro QR**.

### Menu w pasku menu

Kliknij ikonę kodu QR przy zegarze:

| Pozycja | Co robi |
|---|---|
| **Kod QR ze schowka** | to samo co ⌃⌥Q |
| **Kod QR z wpisanego tekstu…** | puste okienko, w którym wpisujesz tekst |
| **Skanuj kod QR z ekranu** | to samo co ⌃⌥S |
| **Ustawienia…** | okno ustawień (⌘, gdy menu jest otwarte) |
| **Sprawdź aktualizacje…** | pyta GitHuba o nową wersję; gdy jest, pozycja zmienia się w **Pobierz nową wersję** |
| **Zakończ** | zamyka aplikację |

## Skróty klawiszowe

| Akcja | Domyślnie | Gdzie działa |
|---|:---:|---|
| Kod QR ze schowka | **⌃⌥Q** (Control + Option + Q) | wszędzie |
| Skanuj kod QR z ekranu | **⌃⌥S** (Control + Option + S) | wszędzie |
| Zamknij okienko | **Esc** | w okienku aplikacji |
| Zamknij Ustawienia | **⌘W** | w oknie Ustawień |

**Zmiana skrótu:** Ustawienia → **Skróty** → kliknij pole ze skrótem → naciśnij nową kombinację.
Esc przerywa nagrywanie, **✕** wyłącza skrót, a **Domyślne** przywraca ⌃⌥Q i ⌃⌥S.

Zasady:

- Skrót musi mieć **co najmniej dwa klawisze specjalne**, w tym ⌃, ⌥ lub ⌘, np. ⌃⌥, ⇧⌘, ⌃⇧.
  Dzięki temu nie zabiera zwykłego pisania: ⌥A to przecież „ą”, a ⇧A to wielkie „A”.
- Klawisze **F1–F20** mogą być same, bez klawiszy specjalnych.
- Obie akcje nie mogą mieć tego samego skrótu.
- Gdy skrót ma już inna aplikacja albo system, Ustawienia pokażą to na czerwono pod polem.

Skróty działają w każdej aplikacji i **nie wymagają** uprawnień Dostępności ani Monitorowania wejścia.

## Ustawienia

Otwierasz je z menu w pasku menu: **Ustawienia…**. Zmiany zapisują się od razu.

| Sekcja | Ustawienie | Domyślnie | Opis |
|---|---|:---:|---|
| 01 Skróty | Kod QR ze schowka | ⌃⌥Q | dowolna kombinacja według zasad wyżej albo brak |
| 01 Skróty | Skanuj kod QR z ekranu | ⌃⌥S | jak wyżej |
| 02 Tworzenie kodu | Korekcja błędów | M · 15% | L, M, Q albo H (patrz tabela niżej) |
| 03 Skanowanie ekranu | Kopiuj odczytany tekst do schowka | włączone | gdy na ekranie jest dokładnie jeden kod |
| 03 Skanowanie ekranu | Zgoda na nagrywanie ekranu | — | pokazuje, czy zgoda jest włączona; jeśli nie, daje przycisk do Ustawień systemowych |
| 04 System | Uruchamiaj przy logowaniu | wyłączone | aplikacja startuje sama po zalogowaniu |

## Ile tekstu mieści kod QR

Im wyższa korekcja błędów, tym większą część kodu może zasłaniać np. logo albo zagięcie kartki,
ale tym mniej tekstu się mieści. Limity dla największego kodu QR (wersja 40):

| Korekcja | Odtworzy do | Maks. bajtów | Kiedy wybrać |
|:---:|:---:|:---:|---|
| **L** | 7% kodu | 2953 | bardzo długi tekst, kod tylko na ekranie |
| **M** (domyślna) | 15% kodu | 2331 | prawie zawsze |
| **Q** | 25% kodu | 1663 | kod do druku |
| **H** | 30% kodu | 1273 | kod na naklejce, plakacie, w trudnych warunkach |

Litery bez ogonków, cyfry i znaki z linków to po **1 bajcie**, polskie litery (ą, ę, ż…)
po **2 bajty**, a emoji zwykle po **4 bajty**.

W praktyce krótszy tekst to mniejszy, prostszy kod, który łatwiej odczytać z daleka.
Do linków warto używać krótkich adresów.

## Prywatność i bezpieczeństwo

- 🌐 **Jedyne połączenie: sprawdzenie aktualizacji.** Jedno zapytanie do `api.github.com` o najnowsze
  wydanie, bez żadnych Twoich danych. Tworzenie i skanowanie kodów działa całkowicie offline.
  Automatyczne sprawdzanie wyłączysz zmienną środowiskową `SMILEYY_NO_UPDATE_CHECK=1`.
- 📸 **Zrzut ekranu tylko w pamięci.** Powstaje na chwilę szukania kodu, nie jest zapisywany na dysku
  ani nigdzie wysyłany. Okienka samej aplikacji i kursor są pomijane.
- 🔗 **Nic nie otwiera się samo.** Link z kodu otwiera się wyłącznie po kliknięciu przycisku, i tylko
  gdy to `http`, `https`, `mailto` albo `tel`. Inne adresy (np. `file:` albo adresy uruchamiające aplikacje)
  możesz najwyżej skopiować.
- 🔐 **Minimum uprawnień.** Bez Dostępności i bez Monitorowania wejścia. Zgoda na nagrywanie ekranu
  jest potrzebna tylko do skanowania.
- 📂 **Ustawienia** są zapisane lokalnie: na Macu w `UserDefaults` (`pl.smileyy.FastQR`),
  na Windowsie w `%APPDATA%\FastQR\settings.json`.

## Rozwiązywanie problemów

<details>
<summary><b>Skrót nic nie robi</b></summary>

- Sprawdź, czy aplikacja działa: w pasku menu powinna być ikona kodu QR.
- Otwórz **Ustawienia → Skróty**. Jeśli skrót jest zajęty przez inną aplikację, zobaczysz tam czerwony
  komunikat. Wybierz wtedy inną kombinację.
- Upewnij się, że skrót nie jest wyłączony (pole pokazuje „brak”).
</details>

<details>
<summary><b>„Potrzebna zgoda na nagrywanie ekranu”, choć zgoda jest włączona</b></summary>

- macOS widzi nową zgodę dopiero po ponownym uruchomieniu aplikacji. Kliknij **Uruchom ponownie**.
- Aplikacja jest podpisana lokalnie (ad hoc), więc po zainstalowaniu nowszej wersji macOS może jej
  nie rozpoznać. Wejdź w **Prywatność i ochrona → Nagrywanie ekranu i dźwięku z systemu**, usuń
  **FastQR** z listy (przycisk „−”), a potem włącz zgodę jeszcze raz.
</details>

<details>
<summary><b>„Nie widzę kodu QR na ekranie”</b></summary>

- Kod musi być **cały widoczny** i niczym niezasłonięty, także przez inne okna.
- Bardzo mały albo rozmazany kod powiększ (⌘+ w przeglądarce, powiększenie w Podglądzie) i spróbuj jeszcze raz.
- Kod na innym biurku (Spaces) albo w zminimalizowanym oknie nie jest widoczny na ekranie, więc go nie znajdzie.
- Odczytywane są kody QR i Micro QR. Inne kody (np. kreskowe, Data Matrix, Aztec) są pomijane.
</details>

<details>
<summary><b>„Za długi tekst”</b></summary>

Kod QR ma limit długości (patrz [tabela](#ile-tekstu-mieści-kod-qr)). Skróć tekst albo wybierz
korekcję **L** w Ustawieniach.
</details>

<details>
<summary><b>Aplikacja nie otwiera się po pobraniu</b></summary>

Przy pierwszym uruchomieniu wejdź w **Ustawienia systemowe → Prywatność i ochrona** i kliknij
**Otwórz mimo to**. Jeśli to nie pomaga, w Terminalu usuń znacznik kwarantanny:

```bash
xattr -dr com.apple.quarantine /Applications/FastQR.app
```
</details>

<details>
<summary><b>Błąd „resource fork, Finder information, or similar detritus not allowed” przy budowaniu</b></summary>

Folder projektu leży w iCloud Drive (Biurko lub Dokumenty), a wynik budowania trafia do środka
projektu. Użyj `./scripts/install.sh`, który buduje w folderze tymczasowym, albo domyślnego DerivedData.
</details>

<details>
<summary><b>„xcodebuild: error: tool 'xcodebuild' requires Xcode”</b></summary>

```bash
sudo xcode-select -s /Applications/Xcode.app
```
</details>

## Budowanie ze źródeł

### macOS

**Wymagania:** macOS 14+, **Xcode 15** lub nowszy (projekt testowany na Xcode 26.1). Bez zewnętrznych
zależności, bez konta deweloperskiego.

**Jedno polecenie (zalecane):**

```bash
git clone https://github.com/SmileyyPK/FastQR.git
cd FastQR
./scripts/install.sh
```

Skrypt zbuduje wersję Release w folderze tymczasowym, zamknie działającą wersję, skopiuje
`FastQR.app` do **Aplikacji** (albo do `~/Applications`, gdy brak uprawnień) i ją uruchomi.

**W Xcode:** otwórz `FastQR.xcodeproj`, wybierz schemat **FastQR** i naciśnij **⌘R**.

**Z terminala:**

```bash
xcodebuild -project FastQR.xcodeproj -scheme FastQR -configuration Release build
```

**Testy** (⌘U w Xcode albo):

```bash
xcodebuild -project FastQR.xcodeproj -scheme FastQR -destination 'platform=macOS' test
```

Testy sprawdzają:

- **generator:** „oczka” w trzech właściwych rogach, pojemność dla każdej korekcji (ostatni bajt się
  mieści, następny już nie), polskie litery liczone jako 2 bajty, biały margines i ostre moduły w PNG;
- **skaner:** kod zrobiony generatorem odczytany przez Vision (linki, polskie znaki i emoji, Wi-Fi,
  długi tekst z korekcją H), mały kod na udawanym ekranie 5K, kilka kodów naraz bez powtórzeń;
- **rozpoznawanie zawartości:** linki, e-mail, telefon, Wi-Fi ze znakami `\;` i `\:`, odrzucanie
  niebezpiecznych adresów (`file:`, `javascript:` i podobnych);
- **schowek:** usuwanie spacji, pomijanie plików z dysku, kopiowanie PNG;
- **skróty:** zasady nagrywania, nazwy klawiszy, zapis w ustawieniach (także wyłączonego skrótu).

### Wersja na Windows

**Wymagania:** Python 3.12. Kod i testy logiki działają też na Macu, ale skróty globalne, zasobnik,
schowek z obrazkami i autostart są tylko na Windowsie.

```powershell
cd windows
py -3.12 -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
python -m fastqr            # uruchomienie
python -m pytest            # testy
pip install pyinstaller
python packaging\build.py   # dist\upload\FastQR-Windows.exe
```

Testy Pythona (25) sprawdzają rozpoznawanie zawartości (te same przypadki co w Swifcie), tworzenie
kodów i ich odczyt przez skaner (polskie znaki, emoji, Wi-Fi, kilka kodów na jednym „ekranie”),
zasady nagrywania skrótów (w tym polskie znaki pod Ctrl+Alt), zapis ustawień i otwieranie
każdego okna. Budowanie `.exe` kończy się testem spakowanego programu: odczytuje kod, który sam
zrobił, i sprawdza, czy ma czcionki.

### Wspólne

**Projekt Xcode** powstaje z `project.yml` narzędziem [XcodeGen](https://github.com/yonaskolb/XcodeGen).
Po dodaniu nowych plików: `xcodegen generate`.

**Ikona** powstaje skryptem (PNG do aplikacji i SVG na stronę):

```bash
swift scripts/make_icon.swift FastQR/Assets.xcassets/AppIcon.appiconset assets/icon.svg
```

## Jak to działa (architektura)

```
FastQR/
├── App/
│   ├── FastQRApp.swift     // @main, MenuBarExtra (menu w pasku menu)
│   └── AppModel.swift          // obie akcje, Ustawienia, nagrywanie skrótów, powitanie, zgoda na ekran
├── QR/
│   ├── QRGenerator.swift       // tekst → siatka modułów → ostry PNG z marginesem
│   ├── QRDetector.swift        // Vision: szukanie kodów na obrazku (+ cztery części ekranu)
│   ├── ScreenScanner.swift     // ScreenCaptureKit: zrzut każdego monitora w pamięci
│   ├── Payload.swift           // link, e-mail, telefon, Wi-Fi albo tekst
│   └── Clipboard.swift         // odczyt tekstu, zapis tekstu lub PNG
├── Hotkeys/
│   ├── HotKeyCenter.swift      // globalne skróty (Carbon RegisterEventHotKey)
│   └── Shortcut.swift          // model skrótu, nazwy klawiszy, zasady nagrywania
├── Panels/
│   ├── PanelController.swift   // pływające okienko jak Spotlight (NSPanel)
│   ├── GeneratorView.swift     // okienko z kodem
│   └── ScanResultView.swift    // wynik skanowania i komunikaty
├── Settings/
│   ├── SettingsStore.swift     // ustawienia w UserDefaults
│   ├── SettingsView.swift      // okno Ustawień
│   └── ShortcutRecorder.swift  // pole do nagrania skrótu
├── Support/                    // motyw, kontrolki w stylu strony, UpdateChecker (aktualizacje z GitHuba)
└── Resources/Fonts/            // Space Grotesk i JetBrains Mono (OFL)
```

**Tworzenie kodu.** `CIQRCodeGenerator` (Core Image) dostaje tekst w UTF-8 i wybraną korekcję.
Jego wynik (1 piksel = 1 moduł) jest zamieniany na siatkę modułów, a potem rysowany od nowa
z całkowitą liczbą pikseli na moduł i marginesem 4 modułów, jak wymaga standard. Dlatego kod jest
ostry w każdym rozmiarze i czytniki łatwo go znajdują. Długość jest sprawdzana przed generowaniem,
więc za długi tekst daje czytelny komunikat zamiast pustego obrazka.

**Skanowanie.** `SCScreenshotManager` (ScreenCaptureKit) robi zrzut każdego monitora w pełnej
rozdzielczości (najpierw tego z kursorem), bez kursora i bez okienek samej aplikacji.
`VNDetectBarcodesRequest` (Vision) szuka kodów QR i Micro QR. Gdy na całym ekranie nic nie znajdzie,
szuka jeszcze w czterech zachodzących na siebie częściach, bo przy zmniejszaniu obrazu z monitora 5K
mały kod mógłby zniknąć. Wyniki są bez powtórzeń i ułożone od góry ekranu.

**Skróty.** `RegisterEventHotKey` (Carbon) działa w każdej aplikacji i nie wymaga uprawnień
Dostępności. Podczas nagrywania nowego skrótu stare są chwilowo wyłączone, żeby dało się nagrać ten sam
skrót jeszcze raz. Nagrywanie działa tylko w oknie Ustawień i kończy się przy jego zamknięciu.

**Okienka.** `NSPanel` z `.nonactivatingPanel`, jak Spotlight: przyjmuje klawiaturę, ale nie aktywuje
aplikacji, więc po zamknięciu fokus od razu wraca do poprzedniej aplikacji. Pojawia się na monitorze,
na którym jest kursor.

**Wersja na Windows** (`windows/fastqr/`) ma te same części w Pythonie:

```
windows/
├── fastqr/
│   ├── app.py              // obie akcje, okienka, skanowanie w tle, powitanie
│   ├── qr.py               // segno: tekst → siatka modułów → ostry PNG z marginesem
│   ├── scanner.py          // mss: zrzut każdego monitora w pamięci; zxing-cpp: szukanie kodów
│   ├── payload.py          // link, e-mail, telefon, Wi-Fi albo tekst
│   ├── shortcut.py         // model skrótu (RegisterHotKey), nazwy klawiszy, zasady nagrywania
│   ├── winsys.py           // WinAPI: skróty globalne, schowek, autostart, jedna kopia programu
│   ├── panels.py           // pływające okienka (customtkinter)
│   ├── settings_window.py  // okno Ustawień
│   ├── settings.py         // ustawienia w JSON
│   ├── tray.py             // ikona w zasobniku (pystray)
│   ├── theme.py, fonts.py  // motyw czarno-czerwony i czcionki strony
│   └── assets/             // ikona i czcionki
├── tests/                  // pytest
└── packaging/              // PyInstaller → FastQR-Windows.exe
```

Skróty używają `RegisterHotKey` we własnym wątku z pętlą komunikatów, a kliknięcia z zasobnika
i wyniki skanowania trafiają do okien przez kolejkę, bo Tk działa tylko w jednym wątku.
Okienko z kodem rysuje obrazek od razu w docelowej liczbie pikseli, z całkowitą liczbą pikseli
na moduł, więc kod jest ostry także przy skalowaniu ekranu 125% czy 150%.

**Rozpoznawanie zawartości.** `Payload` sprawdza początek tekstu (`http(s)://`, `mailto:`, `tel:`,
`WIFI:`). Format Wi-Fi jest rozbierany z obsługą znaków zabezpieczonych `\` (`\;`, `\:`, `\\`).

## Wydawanie nowej wersji

Workflow [`release.yml`](.github/workflows/release.yml) w GitHub Actions uruchamia testy, buduje
**uniwersalną** aplikację na Maca (Apple Silicon + Intel) oraz `.exe` na Windowsa i publikuje
`FastQR-macOS.zip` i `FastQR-Windows.exe` w Releases:

```bash
git tag v1.0.1
git push --tags
```

Numer wersji aplikacji jest brany z tagu. Uruchomienie ręczne (**Actions → release → Run workflow**)
tylko buduje, bez publikowania.

## Odinstalowanie

**macOS:**

1. Menu w pasku menu → **Zakończ**.
2. Usuń `FastQR.app` z folderu **Aplikacje**.
3. Usuń ustawienia:

   ```bash
   defaults delete pl.smileyy.FastQR
   ```

4. Opcjonalnie usuń aplikację z listy w **Prywatność i ochrona → Nagrywanie ekranu i dźwięku z systemu**.

**Windows:**

1. Ikona w zasobniku → **Zakończ** (jeśli był włączony autostart, najpierw wyłącz go w Ustawieniach).
2. Usuń `FastQR-Windows.exe`.
3. Usuń folder z ustawieniami: wpisz `%APPDATA%\FastQR` w pasku adresu Eksploratora i skasuj folder.

## Licencja

[MIT](LICENSE): możesz używać, zmieniać i rozpowszechniać ten kod, jeśli zostawisz informację o autorze.

Czcionki [Space Grotesk](https://github.com/floriankarsten/space-grotesk) i
[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) są na licencji SIL Open Font License
(pliki licencji w `FastQR/Resources/Fonts` i `windows/fastqr/assets/fonts`).

---

<p align="center">Zrobione przez <a href="https://smileyypk.github.io">Smileyy</a> · więcej aplikacji na <a href="https://smileyypk.github.io">smileyypk.github.io</a></p>
