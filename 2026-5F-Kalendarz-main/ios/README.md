# Kalendarz na iPhone • iOS 17 lub nowszy

## Windows i GitHub

1. Rozpakuj ZIP. W swoim lokalnym repozytorium zastąp cały folder ios nowym. Skopiuj również .github/workflows/ios.yml. Jeśli masz już folder .github, zachowaj pozostałe pliki. Na najwyższym poziomie repozytorium powinny być obok siebie ios, .github i pliki_kalendarz. W GitHub Desktop wybierz Commit, potem Push origin. Workflow musi znaleźć się na domyślnej gałęzi. Nie wysyłaj samego ZIP-a.
2. Na GitHubie otwórz Actions → Kalendarz iOS → Run workflow. Wybierz gałąź z poprawkami i zatwierdź. Proces korzysta z maszyny macOS i może zużyć płatne minuty w prywatnym repozytorium. Do budowania nie potrzeba konta Apple.
3. Po zielonym wyniku otwórz wykonanie i w Artifacts pobierz Kalendarz-iOS. Rozpakuj pobrany ZIP tylko raz. W środku powinien być Kalendarz-unsigned.ipa. Jeśli zadanie jest czerwone, otwórz build i sprawdź pierwszy komunikat error: w nieudanym kroku.
4. IPA wymaga podpisania. Na Windows jedną z opcji jest zewnętrzny program Sideloadly (https://sideloadly.io/). Sprawdź jego wymagania dla Windows. Podłącz iPhone przez USB, zaakceptuj połączenie z komputerem, wybierz urządzenie i przeciągnij IPA do programu. Jeśli akceptujesz korzystanie z programu zewnętrznego, użyj własnego konta Apple i kliknij Start. Nie umieszczaj danych konta w repozytorium ani w GitHub Actions.
5. Jeśli iPhone tego wymaga, włącz tryb deweloperski w Ustawienia → Prywatność i ochrona i wykonaj polecenia telefonu. W Ustawienia → Ogólne → VPN i zarządzanie urządzeniem zatwierdź wyłącznie własny profil deweloperski, jeśli pojawi się taki komunikat. Przy darmowym koncie podpis zwykle wymaga odnowienia co 7 dni.

## Mac i Xcode

W Terminalu przejdź do ios, wykonaj kolejno poniższe polecenia (pierwsze wymaga Homebrew).

    brew install xcodegen
    xcodegen generate
    open Kalendarz.xcodeproj

Wybierz symulator iPhone z iOS 17+ i naciśnij ⌘R. Aby uruchomić na telefonie, dodaj konto Apple w Xcode → Settings → Accounts, wybierz target Kalendarz → Signing & Capabilities, włącz automatyczne podpisywanie, wybierz swój Team i unikalny Bundle Identifier. Wybierz podłączony iPhone i naciśnij ⌘R. Skrypt build-ipa.sh tworzy wyłącznie paczkę bez podpisu.

## Co sprawdzić po instalacji

- Wybierz dzień, stuknij plus, wpisz tytuł, godzinę, miejsce i opis. Zamknij i uruchom aplikację. Stuknij wpis, przenieś go na inny dzień, a następnie usuń.
- Sprawdź przejście grudzień–styczeń, przycisk Dziś oraz 29 lutego 2028 w przeliczniku.
- W ustawieniach wybierz Polskę i sprawdź 11 listopada. Dostępność świąt zależy od kraju i roku w Nager.Date. Pierwsze pobranie wymaga internetu. Aplikacja przechowuje pobrane lata w pamięci podręcznej.
- Siatka jest gregoriańska. Przelicznik pokazuje pięć systemów dat, a motyw zmienia kolor akcentów. Wydarzenia są lokalne, bez synchronizacji z Androidem lub Kalendarzem Apple. Usunięcie aplikacji może usunąć wpisy.
