# QR w sekundę: kody QR pod skrótem na macOS

Mała aplikacja w pasku menu z dwoma skrótami:

- **⌃⌥Q**: tekst lub link ze schowka od razu zamienia się w kod QR. Kod skopiujesz jako
  obrazek, zapiszesz jako PNG albo przeciągniesz do innej aplikacji.
- **⌃⌥S**: aplikacja szuka kodu QR na ekranie i go odczytuje. Wynik od razu trafia do
  schowka, a link otworzysz jednym kliknięciem.

Działa bez internetu. Nie ma ikony w Docku, tylko ikonę kodu QR w pasku menu.

## Co potrafi

- **Kod ze schowka:** kopiujesz link, naciskasz ⌃⌥Q i kod jest na środku ekranu. Tekst
  możesz jeszcze poprawić w okienku, kod zmienia się na bieżąco.
- **Kod z wpisanego tekstu:** z menu w pasku menu, gdy w schowku nic nie ma.
- **Eksport:** „Kopiuj obraz” (PNG ok. 1000 px, ostre krawędzie), „Zapisz PNG…”
  albo przeciągnięcie kodu do Findera, Wiadomości czy Maila.
- **Skanowanie ekranu:** znajduje kody na wszystkich monitorach, także małe, i kilka naraz.
- **Rozpoznaje zawartość:** link (przycisk „Otwórz link”), e-mail, telefon i Wi-Fi
  (pokazuje nazwę sieci i hasło, które skopiujesz osobnym przyciskiem).
- **Bezpieczne otwieranie:** otwiera tylko adresy `http`, `https`, `mailto` i `tel`, i tylko
  po kliknięciu. Nic nie otwiera się samo.
- **Ustawienia:** własne skróty, poziom korekcji błędów (L, M, Q, H), automatyczne
  kopiowanie wyniku skanowania, uruchamianie przy logowaniu.
- **Polskie znaki** w kodzie działają (UTF-8).

## 📥 Pobierz

Gotowa wersja, bez instalowania Xcode, jest w [Releases](https://github.com/SmileyyPK/QRwSekunde/releases/latest) i na stronie [smileyypk.github.io](https://smileyypk.github.io):

| System | Plik |
|---|---|
| macOS 14+ (Apple Silicon i Intel) | [QRwSekunde-macOS.zip](https://github.com/SmileyyPK/QRwSekunde/releases/latest/download/QRwSekunde-macOS.zip) |

Aplikacja nie jest podpisana płatnym certyfikatem Apple, więc przy pierwszym uruchomieniu wybierz **Ustawienia systemowe → Prywatność i ochrona → Otwórz mimo to**.

## Wymagania

- Mac z **macOS 14 (Sonoma)** lub nowszym (Apple Silicon albo Intel)
- Do budowania: **Xcode 15** lub nowszy (darmowy, z App Store). Projekt testowany na Xcode 26.1.
- Brak zewnętrznych zależności i kont deweloperskich.

## Instalacja ze źródeł

```bash
git clone https://github.com/SmileyyPK/QRwSekunde.git
cd QRwSekunde
./scripts/install.sh
```

Skrypt zbuduje wersję Release, skopiuje `QRwSekunde.app` do folderu **Aplikacje**
(albo do `~/Applications`, jeśli brak uprawnień) i ją uruchomi.

W Xcode: otwórz `QRwSekunde.xcodeproj`, wybierz schemat **QRwSekunde** i naciśnij **⌘R**.
Testy uruchomisz przez **⌘U** albo:

```bash
xcodebuild -project QRwSekunde.xcodeproj -scheme QRwSekunde -destination 'platform=macOS' test
```

Gdy `xcodebuild` mówi, że wymaga Xcode: `sudo xcode-select -s /Applications/Xcode.app`.

## Zgoda na nagrywanie ekranu

Skanowanie potrzebuje zgody **Nagrywanie ekranu i dźwięku z systemu**, bo bez niej macOS
nie pozwala zrobić zrzutu ekranu. Przy pierwszym ⌃⌥S system zapyta o zgodę, a aplikacja
pokaże przycisk do właściwego miejsca w Ustawieniach systemowych. Po włączeniu zgody
uruchom aplikację ponownie (przycisk **Uruchom ponownie** w okienku).

Zrzut ekranu powstaje tylko w pamięci, na chwilę szukania kodu. Nie jest nigdzie zapisywany
ani wysyłany. Tworzenie kodów ze schowka żadnej zgody nie wymaga.

Po zainstalowaniu nowszej wersji aplikacji, macOS może poprosić o zgodę jeszcze raz, bo aplikacja jest
podpisana lokalnie (ad hoc). Wtedy wyłącz i włącz ją ponownie na liście w Ustawieniach.

## Obsługa

| Czynność | Efekt |
|---|---|
| ⌃⌥Q | kod QR z tekstu lub linku ze schowka |
| ⌃⌥S | skanowanie ekranu w poszukiwaniu kodów QR |
| Esc albo klik obok | zamyka okienko |
| Przeciągnięcie kodu | upuszcza plik `kod-qr.png` w innej aplikacji |

Menu w pasku menu: **Kod QR ze schowka**, **Kod QR z wpisanego tekstu…**,
**Skanuj kod QR z ekranu**, **Ustawienia…**, **Zakończ**.

Skróty zmienisz w Ustawieniach: kliknij pole i naciśnij nową kombinację (Esc przerywa).
Skrót musi mieć co najmniej dwa klawisze specjalne (np. ⌃⌥ albo ⇧⌘), żeby nie zabierał
polskich znaków typu ⌥A = „ą”. Klawisze F1–F20 mogą być same. Jeśli inna aplikacja ma już
ten skrót, zobaczysz to w Ustawieniach.

### Odinstalowanie

1. Menu w pasku menu → **Zakończ**.
2. Usuń `QRwSekunde.app` z folderu Aplikacje.
3. Ustawienia usuniesz poleceniem `defaults delete pl.smileyy.QRwSekunde`.

## Architektura

```
QRwSekunde/
├── App/
│   ├── QRwSekundeApp.swift     // @main, MenuBarExtra (menu w pasku menu)
│   └── AppModel.swift          // obie akcje, okno Ustawień, powitanie, zgoda na ekran
├── QR/
│   ├── QRGenerator.swift       // tekst → siatka modułów → ostry PNG z marginesem
│   ├── QRDetector.swift        // Vision: szukanie kodów na obrazku
│   ├── ScreenScanner.swift     // ScreenCaptureKit: zrzut każdego monitora w pamięci
│   ├── Payload.swift           // link, e-mail, telefon, Wi-Fi albo tekst
│   └── Clipboard.swift         // odczyt tekstu i zapis tekstu lub PNG
├── Hotkeys/
│   ├── HotKeyCenter.swift      // globalne skróty (Carbon RegisterEventHotKey)
│   └── Shortcut.swift          // model skrótu, nazwy klawiszy, reguły nagrywania
├── Panels/                     // pływające okienka: kod, wynik skanu, komunikaty
├── Settings/                   // ustawienia (UserDefaults), okno, nagrywanie skrótów
└── Support/                    // motyw czarno-czerwony i kontrolki w stylu strony
```

**Tworzenie kodu.** `CIQRCodeGenerator` dostaje tekst w UTF-8 i wybrany poziom korekcji.
Wynik (1 piksel = 1 moduł) jest zamieniany na siatkę modułów, a potem rysowany od nowa
z całkowitą liczbą pikseli na moduł i marginesem 4 modułów, jak wymaga standard. Dzięki
temu kod jest ostry w każdym rozmiarze. Przed generowaniem sprawdzana jest pojemność
(np. 2331 bajtów przy korekcji M), więc za długi tekst daje czytelny komunikat.

**Skanowanie.** `SCScreenshotManager` robi zrzut każdego monitora w pełnej rozdzielczości,
bez kursora i bez okienek samej aplikacji. `VNDetectBarcodesRequest` szuka kodów QR
i Micro QR. Gdy na całym ekranie nic nie znajdzie, szuka jeszcze w czterech zachodzących
na siebie częściach ekranu, bo na monitorze 5K mały kod mógłby zniknąć przy zmniejszaniu.
Wyniki są bez powtórzeń, od góry ekranu.

**Skróty.** `RegisterEventHotKey` działa w każdej aplikacji i nie wymaga uprawnień
Dostępności ani Monitorowania wejścia. Podczas nagrywania nowego skrótu stare są
wyłączone, żeby dało się nagrać ten sam skrót ponownie.

**Okienka.** `NSPanel` z `.nonactivatingPanel`, jak Spotlight: przyjmuje klawiaturę, ale nie
aktywuje aplikacji, więc po zamknięciu fokus od razu wraca do poprzedniej aplikacji.

**Testy.** Generator (oczka w rogach, pojemność dla każdej korekcji, margines), skaner
(kod zrobiony generatorem odczytany przez Vision, także polskie znaki, mały kod na ekranie
5K i kilka kodów naraz), rozpoznawanie zawartości (w tym Wi-Fi ze znakami `\;`), schowek
i skróty z zapisem w ustawieniach.

## Prywatność i bezpieczeństwo

- Zero połączeń sieciowych.
- Zrzut ekranu tylko w pamięci, nigdy nie zapisywany ani wysyłany.
- Nie wymaga uprawnień Dostępności. Zgoda na nagrywanie ekranu jest potrzebna tylko do skanowania.
- Linki z kodów otwierają się wyłącznie po kliknięciu i tylko dla `http`, `https`, `mailto`, `tel`.

## Licencja

MIT: możesz używać, zmieniać i rozpowszechniać ten kod, jeśli zostawisz informację o autorze. Pełna treść jest w pliku [LICENSE](LICENSE).
Czcionki Space Grotesk i JetBrains Mono są na licencji SIL Open Font License (pliki w `QRwSekunde/Resources/Fonts`).
