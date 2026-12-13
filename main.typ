// Sprawozdanie końcowe — zajęcia nr 9 (blok P5, podsumowanie).
// Kompilacja: typst compile main.typ 33096_33106_raport_koncowy.pdf
// Zbiera wyniki z zajęć nr 1–8 w kolejności bloków P1–P5.
// Wskaźniki baseline liczone są z kod/wywolania.json, tak jak w sprawozdaniu nr 1.

#import "szablon/template.typ": (
  listing, odnosnik, praca, rysunek, spis-tresci, tabela,
)

#let knobs = (
  kod: (
    numeracja: false,
    ramka: true,
    kolor-ramki: rgb("#000000"),
  ),
)

#show: praca.with(
  tytul: [Niezawodność systemu zarządzania\ kontem bankowym — sprawozdanie końcowe],
  przedmiot: [NIEZAWODNOŚĆ SYSTEMÓW INFORMATYCZNYCH],
  autorzy: (
    "Maciej Wójs 33106",
    "Arkadiusz Ryczek 33096",
  ),
  prowadzacy: [mgr inż. Daniel Drozd],
  knobs: knobs,
)

// --- Baseline z zajęć nr 1 -------------------------------------------------
#let dane = json("/kod/wywolania.json")
#let sesja = dane.wywolania
#let n = sesja.len()
#let awarie = sesja.filter(w => w.awaria)
#let k = awarie.len()
#let numery = awarie.map(w => w.nr)
#let wczesniejsze = (0,) + numery.slice(0, numery.len() - 1)
#let delty = numery.zip(wczesniejsze).map(para => para.at(0) - para.at(1))
#let suma = delty.fold(0, (s, x) => s + x)
#let mttf = suma / k
#let przyczyny = {
  let znalezione = ()
  for w in awarie {
    if w.przyczyna not in znalezione {
      znalezione.push(w.przyczyna)
    }
  }
  znalezione
}
#let kloc = dane.linie / 1000
#let gestosc = przyczyny.len() / kloc
#let pl(x) = str(x).replace(".", ",")

#let naglowek-tabeli = rgb("#e8e8e8")
#let tak = [●]
#let nie = [–]

#spis-tresci()

#show figure.where(kind: "listing"): it => block(breakable: false, it)

= System testowany i zespół

Sprawozdanie przygotowali Maciej Wójs (33106) i Arkadiusz Ryczek (33096). Kod, testy, konfiguracja CI i wszystkie sprawozdania cząstkowe są w repozytorium #link("https://github.com/MaciejWojs/NSI")[github.com/MaciejWojs/NSI]. Sprawozdania z poszczególnych zajęć leżą w katalogu `Raporty/`, a to sprawozdanie łączy je w jedną całość.

Prowadzący przydzielił zespołowi wariant C modułu `BankSystem`, zapisany w pliku `API.py`. System zakłada konta z dziesięciocyfrowym numerem z cyfrą kontrolną, przyjmuje wpłaty i wypłaty, wykonuje przelewy wewnętrzne, nalicza odsetki, zwraca historię operacji w okresie i wyciąg miesięczny. Wypłaty mają dzienny limit 5000 liczony razem z przelewami wychodzącymi, a pojedynczy przelew limit systemowy 1 000 000. Przelew do innego banku idzie przez `ZewnetrznyProcesor`, który z założenia zawodzi losowo. Kontrakt opisuje `docs/sut_dokumentacja.pdf`.

Przez cały semestr testowany był ten sam plik. Logika `API.py` nie zmieniła się od 10 października 2026. Commit `03a1fdc` z 12 października poprawił tylko formatowanie, przez co plik urósł z 250 do 264 linii. Usterek znalezionych w SUT nie naprawialiśmy: zadaniem było je wykryć i opisać, a testy, które je pokazują, zostały w zestawie jako `xfail`. Jedyny nowy kod produkcyjny to wzorzec odporności w `odpornosc.py` z zajęć nr 8, który owija SUT z zewnątrz.

Środowisko: Python 3.12, menedżer `uv`, pytest 9.1.1 z pytest-cov, pytest-gremlins, radon, pylint, flake8, scipy i matplotlib. Wersje są zamrożone w `uv.lock`. Każdy wynik z tego sprawozdania odtwarza się po `uv sync` poleceniem z dodatku na końcu.

= Baseline: logger awarii, MTTF i gęstość defektów

Każda metoda SUT jest owinięta dekoratorem `niezawodnosc_logger`. Gdy metoda zgłosi wyjątek, dekorator dopisuje do `awarie.jsonl` linię JSON z czasem, nazwą funkcji, argumentami oraz typem i treścią błędu, a potem przekazuje wyjątek dalej. Log nie jest licznikiem awarii: zapisuje też poprawne odmowy, na przykład wypłatę ponad saldo.

Skrypt `api_calls.py` wykonał #n wywołań: zwykłe operacje, puste dane, liczby ujemne, bardzo dużą kwotę i znaki specjalne. Przed każdym wywołaniem wypisuje oczekiwane zachowanie wzięte z dokumentacji. Awarią nazywamy różnicę między tym oczekiwaniem a wynikiem. Wystąpiły #k awarie, w wywołaniach #numery.map(str).join(", "). Zestawia je tabela #odnosnik(<awarie>).

#tabela(
  [Awarie znalezione w sesji eksploracyjnej (zajęcia nr 1)],
  text(size: 9pt, table(
    columns: (auto, 1fr, 0.7fr, 1.2fr, 1.1fr),
    align: (center, left, left, left, left),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*\#*], [*Typ*], [*Dotkliwość*], [*Oczekiwane*], [*Faktyczne*],
    ..awarie
      .map(w => (
        [#w.nr],
        w.przyczyna,
        w.dotkliwosc,
        w.oczekiwane,
        raw(w.faktyczne),
      ))
      .flatten(),
  )),
) <awarie>

Odstępy od początku sesji do pierwszej awarii i między kolejnymi wynoszą #delty.map(str).join(", ") wywołań. Średni odstęp, liczony w wywołaniach, to MTTF = (#delty.map(str).join(" + ")) / #k = #pl(calc.round(mttf, digits: 2)) wywołania. Awarie mają #przyczyny.len() różne przyczyny. W chwili pomiaru `API.py` liczył #dane.linie linii, więc gęstość defektów wyniosła #przyczyny.len() / #pl(kloc) = #calc.round(gestosc) usterek na tysiąc linii. Po zmianie samego formatowania (264 linie) ta sama liczba usterek daje 11,4 na tysiąc linii.

Te trzy awarie wracają w każdym kolejnym bloku. Ostatni rozdział, „Podsumowanie”, pokazuje, która technika którą z nich wykryła.

= Testy strukturalne: pokrycie i testy mutacyjne

== Pokrycie kodu

Testy jednostkowe są w `tests/test_BankSystem.py` i `tests/test_Konto.py`. Pokrycie mierzy pytest-cov tylko dla `API.py`, osobno instrukcje i gałęzie. Plik ma 187 instrukcji i 58 gałęzi. Pierwsze cztery testy ścieżki szczęśliwej wykonywały 62,0% instrukcji i 27,6% gałęzi. Po zajęciach nr 2, przy 27 przypadkach w 17 funkcjach, wynik wyniósł 71,1% i 43,1%. Na zajęciach nr 3 dopisaliśmy testy pod przetrwałe mutanty i niepokryte metody (`nalicz_odsetki`, `historia_w_okresie`, `wyciag_miesieczny`, `przelew_zewnetrzny`). Od zajęć nr 4 pełny zestaw daje 99,2% pokrycia gałęzi. Przebieg pokazuje tabela #odnosnik(<pokrycie>).

#tabela(
  [Pokrycie `API.py` w kolejnych etapach],
  table(
    columns: (1.6fr, auto, auto, auto),
    align: (left, center, center, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Etap*], [*Testy*], [*Instrukcje*], [*Gałęzie*],
    [Start, ścieżka szczęśliwa], [4], [62,0%], [27,6%],
    [Po zajęciach nr 2], [27 przypadków], [71,1%], [43,1%],
    [Od zajęć nr 4 do dziś, pełny zestaw], [45 + 6 xfail], [—], [99,2%],
  ),
) <pokrycie>

Po złożeniu wszystkich zestawów jedyna niewykonana linia to `time.sleep` w `ZewnetrznyProcesor.wyslij_przelew` (wiersz 76). Wykonuje się tylko przy ustawionym `opoznienie_s`, a testy tego parametru nie używają. Próg 80% gałęzi jest wpisany w `pyproject.toml` i w pipeline CI.

== Testy mutacyjne

Pokrycie mówi, że linia się wykonała, ale nie mówi, czy asercja zareagowałaby na błąd w tej linii. Na zajęciach nr 3 sprawdziliśmy to wtyczką pytest-gremlins. Pierwsze uruchomienie bez ograniczenia zakresu zmutowało całe drzewo razem z `.venv`: 16 381 mutantów i mutation score 3%. Wynik nie dotyczył SUT. Po wpisaniu `paths = ["API.py"]` w sekcji `[tool.pytest-gremlins]` mutantów było 75, zabitych 63, przetrwałych 12. Mutation score wyniósł 84%.

#rysunek(
  image("rys/porownanie.png", width: 92%),
  [Raport pytest-gremlins przed ustawieniem ścieżki do `API.py` i po nim],
) <gremlins>

Żaden z dwunastu przetrwałych mutantów nie był równoważny. Prawie wszystkie leżą na progach: `kwota <= 0` przesunięte do `<= 1`, `kwota > saldo` zamienione na `>=`, limit 5000 i limit 1 000 000 z `>` na `>=`. Testy sprawdzały wartości daleko od progu, więc linia była pokryta, a zmiana operatora przechodziła. Dwa mutanty warunku daty i typu w `_suma_dzisiejszych_wyplat` przetrwały, bo test limitu miał pustą historię. Ta obserwacja ustawiła testy funkcjonalne na zajęciach nr 4: każdy próg jest tam sprawdzony wartością równą progowi i wartością o grosz wyższą.

= Testy funkcjonalne i niefunkcjonalne

== Klasy równoważności i tablice decyzyjne

Testy w `tests/functional-black-box/` są pisane od strony dokumentacji, a nie kodu. Wybrane metody to `utworz_konto` (numer konta), `wplac`, `wyplac`, `przelew` i jeden przypadek graniczny `historia_w_okresie`. Dla numeru konta i kwoty rozpisaliśmy klasy równoważności, dla limitów wartości brzegowe, a dla `wyplac` i `przelew` tablice decyzyjne. Tabela #odnosnik(<decyzja>) to tablica decyzyjna wypłaty. Znak „–” oznacza, że warunek nie ma już wpływu na wynik.

#tabela(
  [Tablica decyzyjna `wyplac` (zajęcia nr 4)],
  table(
    columns: (auto, auto, auto, auto, auto, 1fr),
    align: (center, center, center, center, center, left),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Konto*], [*Blokada*], [*Kwota > 0*], [*Środki*], [*Limit*], [*Wynik*],
    [nie], [–], [–], [–], [–], [KontoNieIstnieje],
    [tak], [tak], [–], [–], [–], [KontoZablokowane],
    [tak], [nie], [nie], [–], [–], [ValueError],
    [tak], [nie], [tak], [nie], [–], [ValueError],
    [tak], [nie], [tak], [tak], [nie], [ValueError],
    [tak], [nie], [tak], [tak], [tak], [wypłata wykonana],
  ),
) <decyzja>

Wartości brzegowe przeszły: kwota równa saldu, wypłata dokładnie 5000, suma przelewu 3000 i wypłaty 2000, przelew dokładnie 1 000 000 są przyjmowane, a grosz więcej jest odrzucany. Dokumentacja mówi o „przekroczeniu” progu, kod porównuje ostro, więc wartość równa progowi jest dozwolona po obu stronach.

Plik zawiera 14 testów: 8 przechodzi, a 6 jest oznaczonych `pytest.mark.xfail`, bo implementacja robi co innego niż dokumentacja. Po zdjęciu znacznika (`pytest --runxfail`) każdy z nich pada. Rozbieżności zbiera tabela #odnosnik(<rozbieznosci>).

#tabela(
  [Rozbieżności między dokumentacją a `API.py` (testy xfail)],
  table(
    columns: (1.15fr, 0.9fr, 1.3fr),
    align: (left, left, left),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Wywołanie*], [*Dokumentacja*], [*Faktycznie*],
    [`wyplac(nr, "abc")`], [TypeError], [`decimal.InvalidOperation`],
    [`wyplac(nr, "100")`], [TypeError], [wypłata wykonana],
    [`przelew(..., "abc")`], [TypeError], [`decimal.InvalidOperation`],
    [`przelew(..., "100")`], [TypeError], [przelew wykonany],
    [`przelew` na brakujący cel], [KontoNieIstnieje], [`KeyError` (wiersz 188)],
    [`historia_w_okresie` z datami granicznymi], [obie granice w wyniku], [tylko wpisy ze środka przedziału],
  ),
) <rozbieznosci>

Dwie z tych rozbieżności zestaw strukturalny utrwalił jako poprawne: test przelewu na brakujące konto oczekuje `KeyError`, a test historii porównuje wynik z listą bez dat granicznych. Oba testy pisaliśmy na podstawie kodu, więc sprawdzają jego obecne zachowanie, a nie wymagania z dokumentacji.

== Obciążenie i współbieżność

Testy w `tests/lab5/` sprawdzają dwie rzeczy, których test pojedynczego wywołania nie widzi. Test współbieżności uruchamia 1000 wątków, które po wspólnej barierze wpłacają po 10 na jedno konto, i oczekuje salda 10 000. `wplac` zmienia saldo bez blokady (`przelew` blokadę bierze). Test powtórzony 20 razy przeszedł 20 razy, za każdym razem z saldem 10 000. Rozjazdu salda nie zaobserwowaliśmy. Brak blokady nadal jest usterką, bo przełączanie wątków jest niedeterministyczne i seria 20 przebiegów nie dowodzi poprawności.

Test obciążenia wykonuje milion wpłat po 1 na jedno konto, raz w pętli, raz w 10 wątkach. Wyniki są w tabeli #odnosnik(<obciazenie>). Dziesięć wątków nie skraca czasu wyraźnie, bo interpreter w danej chwili wykonuje kod bajtowy jednego wątku.

#tabela(
  [Czas i przepustowość miliona wpłat (zajęcia nr 5)],
  table(
    columns: (1.4fr, auto, auto),
    align: (left, center, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Wariant*], [*Czas*], [*Przepustowość*],
    [Sekwencyjnie], [1,58 s], [631 063 op/s],
    [Równolegle, 10 wątków], [1,52 s], [657 713 op/s],
  ),
) <obciazenie>

= Analiza statyczna i przegląd kodu

Radon 6.0.1 policzył dla `API.py` 25 bloków o średniej złożoności cyklomatycznej A (2,76) i indeks utrzymywalności 38,81, powyżej progu 20 z instrukcji. Najwyższą złożoność ma `wyciag_miesieczny` (6). `_numer_poprawny`, `wyplac`, `przelew` i `przelew_zewnetrzny` mają po 5. Żadna metoda nie wychodzi z pasma 1–10.

Pylint 4.1.4 ocenił plik na 8,58/10 (24 uwagi), flake8 7.5.0 zgłosił 9 uwag. Zasadne okazały się: brak docstringów (14), zbędne `pass` w klasach wyjątków (3) i f-string bez podstawienia (`W1309`/`F541`, wiersze 127 i 190). Ten ostatni to ta sama usterka, którą na zajęciach nr 1 pokazała awaria nr 13: podwójna klamra w `f"Konto {{numer}} juz istnieje"` wstawia do komunikatu dosłowny tekst `{numer}`. Pozostałe uwagi (nazwa modułu, długość linii, nieużywane argumenty atrapy procesora, za mało metod publicznych) uznaliśmy za fałszywe alarmy.

Przy przeglądzie kodu znaleźliśmy miejsca, których narzędzia nie zgłosiły: cel przelewu czytany wprost ze słownika (`self.konta[numer_do]`, stąd `KeyError`), otwarty warunek `od < data_operacji < do` w `historia_w_okresie`, brak `isinstance` w `wyplac`, `przelew` i `przelew_zewnetrzny` oraz zapis salda poza `self._lock` we `wplac` i `wyplac`. Są to te same miejsca co w tabeli #odnosnik(<rozbieznosci>) i w teście współbieżności.

Metody o złożoności 5, `wyplac` i `przelew`, sprawiały problemy także w testach, bo dotyczyły ich przetrwałe mutanty progów i rozbieżności typu kwoty. Z kolei `historia_w_okresie` ma złożoność 3, a jej usterka to jeden zły operator. Złożoność liczy decyzje w kodzie i nie odróżnia warunku poprawnego od błędnego.

= Automatyzacja: pipeline CI

Pipeline jest w `.github/workflows/run-tests.yml` i uruchamia się przy każdym `push` i pull requeście w GitHub Actions. Każdy job pobiera kod, instaluje `uv` i robi `uv sync` z lockfile'a, więc środowisko jest takie samo jak lokalnie. Joby testowe idą równolegle i każdy zapisuje częściowe dane pokrycia. Job pokrycia czeka na sukces wszystkich, łączy dane (`coverage combine`) i kończy się błędem, gdy pokrycie gałęzi `API.py` spadnie poniżej 80%. Kod wyjścia pytest ani `coverage` nie jest przechwytywany, więc czerwony wynik zostaje czerwony. Układ jobów jest w tabeli #odnosnik(<ci>).

#tabela(
  [Joby pipeline'u `Testy`],
  table(
    columns: (1.2fr, 1.5fr, auto),
    align: (left, left, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Job*], [*Zakres*], [*Pokrycie częściowe*],
    [Testy jednostkowe (P2)], [`tests/test_Konto.py`, `tests/test_BankSystem.py`], [97,1%],
    [Testy funkcjonalne (P3)], [`tests/functional-black-box`], [75,5%],
    [Testy niefunkcjonalne (P3)], [`tests/lab5`], [39,6%],
    [Testy odporności (P5)], [`tests/lab8`], [—],
    [Pokrycie kodu], [po sukcesie czterech jobów, próg 80%], [99,2%],
  ),
) <ci>

Pokrycia częściowe pochodzą z zielonego przebiegu z 6 grudnia 2026 (commit `d826acb`). Job testów odporności dodaliśmy na zajęciach nr 9, bo przegląd repozytorium według listy kontrolnej pokazał, że testy retry z zajęć nr 8 nie były uruchamiane w CI.

Pipeline był też czerwony. Pierwszy push workflow 12 października 2026 dał „7 passed”, ale pokrycie 58,4% przy progu 80 zakończyło job kodem 1. Gdyby wynik pytest decydował sam, ten push wyglądałby na bezpieczny. Na obecnym pipeline padnięcie dowolnego zestawu blokuje job pokrycia, a próg 80% pilnuje łącznego wyniku, nie częściowego.

= Model wzrostu niezawodności i wzorzec odporności

== Model Goel-Okumoto

Do 32 usterek ze wspólnego zbioru `docs/laby/usterki_historyczne.csv` dopasowaliśmy model Goel-Okumoto $m(t) = N (1 - e^(-b t))$, gdzie $N$ to szacowana całkowita liczba usterek, a $b$ tempo ich wykrywania. Czasy wykrycia posortowaliśmy rosnąco, $i$-ty punkt ma skumulowaną liczbę $i$. Parametry liczy `scipy.optimize.curve_fit` w `scripts/dopasuj_goel_okumoto.py`, z punktem startowym $N_0 = 50$, $b_0 = 0.02$.

#tabela(
  [Dopasowanie modelu Goel-Okumoto],
  table(
    columns: (1.8fr, auto),
    align: (left, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Wielkość*], [*Wartość*],
    [Usterki w zbiorze], [32],
    [Ostatni czas wykrycia], [52,65 h],
    [$N$ (odchylenie std.)], [48,4 (3,62)],
    [$b$ (odchylenie std.)], [0,0196 (0,00212)],
    [$m$ w ostatnim czasie], [31,1],
    [Szacowana liczba pozostałych usterek], [16,4],
  ),
) <go>

#rysunek(
  image("rys/goel_okumoto.png", width: 13cm),
  [Skumulowana liczba usterek i dopasowana krzywa Goel-Okumoto],
) <wykres>

Model przy 52,65 h daje 31,1 usterki wobec 32 zaobserwowanych, więc dobrze opisuje dane. Asymptota $N$ = 48,4 leży wyraźnie nad ostatnim punktem, a krzywa nadal rośnie. Do znalezienia zostaje około 16 usterek, jedna trzecia oszacowania. Na tej podstawie nie uznajemy testowania za zakończone, bo według modelu w systemie zostałoby jeszcze kilkanaście usterek. Dopasowanie wykonaliśmy na wspólnym zbiorze historycznym. Nasz wariant C ma za mało usterek (trzy w sesji eksploracyjnej, sześć rozbieżności w testach funkcjonalnych), żeby krzywa odwzorowała trend, a nie szum.

== Retry z exponential backoff

`BankSystem.przelew_zewnetrzny` woła procesor płatności raz. Przy `ProcesorNiedostepny` wyjątek wychodzi do klienta. `przelew_z_ponawianiem` w `odpornosc.py` owija tę metodę bez zmiany SUT: przy niedostępności procesora czeka $2^(k-1)$ s po $k$-tej nieudanej próbie i ponawia, maksymalnie trzy razy. Saldo zmienia się dopiero po potwierdzeniu księgowania, bo tak działa sama metoda banku. Funkcja oczekiwania jest wstrzykiwana, więc testy nie śpią.

#listing(
  [Ponawianie przelewu zewnętrznego (`odpornosc.py`)],
  ```python
  for proba in range(1, maks_prob + 1):
      try:
          return bank.przelew_zewnetrzny(
              numer_z, numer_docelowy, kwota, procesor=procesor
          )
      except ProcesorNiedostepny:
          if proba == maks_prob:
              raise
          czekaj(2 ** (proba - 1))
  ```,
)

#tabela(
  [Testy retry (`tests/lab8/test_retry.py`)],
  table(
    columns: (1.8fr, auto, auto, auto),
    align: (left, center, center, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Przypadek*], [*Wywołania*], [*Odstępy*], [*Saldo*],
    [Naiwnie, $p = 1$], [1], [—], [1000],
    [Retry, awaria, awaria, sukces], [3], [1 s, 2 s], [900],
    [Retry, $p = 1$], [3], [1 s, 2 s], [1000],
  ),
) <retry>

Na zaliczenie przygotowaliśmy demonstrację `scripts/demo_odpornosc.py`. Używa prawdziwego `ZewnetrznyProcesor` z prawdopodobieństwem awarii 0,6 i generatorem z ziarnem 7, który daje kolejno awarię, awarię i sukces. Ten sam procesor najpierw obsługuje wywołanie naiwne, potem retry. Wynik jest w listingu #odnosnik(<demo>).

#listing(
  [Wynik `uv run python scripts/demo_odpornosc.py`],
  plik: "/kod/demo.txt",
) <demo>

Retry pomaga przy chwilowej niedostępności. Przy trwałej awarii klient dostaje ten sam wyjątek, tylko po trzech próbach i trzech sekundach. Circuit breaker, który przy serii awarii przestałby wołać procesor, nie był implementowany.

= Podsumowanie

Tabela #odnosnik(<macierz>) zestawia usterki i słabe miejsca SUT z technikami, które je wykryły. „Utrwalona” oznacza, że test przechodził, bo asercja była napisana pod błędne zachowanie.

#tabela(
  [Która technika wykryła którą usterkę],
  text(size: 9pt, table(
    columns: (1.9fr, auto, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center, center),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Usterka*], [*Ekspl.*], [*Pokrycie*], [*Mutacje*], [*Black-box*], [*Nie\ funkc.*], [*Statyczna*],
    [`KeyError` przy przelewie na brakujące konto], tak, [utrwalona], nie, tak, nie, tak,
    [otwarty przedział dat w `historia_w_okresie`], tak, [utrwalona], nie, tak, nie, tak,
    [literalne `{numer}` w komunikacie], tak, nie, nie, nie, nie, tak,
    [brak kontroli typu kwoty w `wyplac`, `przelew`], nie, nie, nie, tak, nie, tak,
    [niesprawdzone progi kwoty, salda i limitów], nie, nie, tak, [zamknięte], nie, nie,
    [zapis salda bez blokady we `wplac`], nie, nie, nie, nie, [nie wykrył], tak,
    [pojedyncza próba przy procesorze płatności], nie, nie, nie, nie, nie, [dokum.],
  )),
) <macierz>

Za najważniejszy wniosek z semestru uznajemy to, że wysokie pokrycie nie świadczy o poprawności. Od zajęć nr 4 zestaw ma 99,2% pokrycia gałęzi i 84% mutation score, a mimo to dwie usterki znalezione w sesji eksploracyjnej na zajęciach nr 1 były w nim zapisane jako zachowanie poprawne. Testy strukturalne pisaliśmy na podstawie kodu, więc utrwaliły jego zachowanie razem z błędami. Rozbieżności z kontraktem wyszły dopiero przy testach pisanych od strony dokumentacji i przy czytaniu kodu.

Poszczególne techniki wykryły różne usterki i żadna nie zastępuje pozostałych. Żadna kolumna tabeli #odnosnik(<macierz>) nie pokrywa wszystkich wierszy. Testy mutacyjne znalazły luki w danych testowych, których nie pokazały ani pokrycie, ani eksploracja. Analiza statyczna i przegląd kodu wskazały brak blokady, którego 20 przebiegów testu współbieżności nie ujawniło. Model Goel-Okumoto mówi, że na wspólnym zbiorze zostaje jeszcze około 16 usterek, więc testowania nie można jeszcze uznać za zakończone.

Integrację z niestabilnym procesorem płatności udało się wzmocnić bez zmiany SUT, przez funkcję owijającą w `odpornosc.py`. Retry zamienia chwilową niedostępność w opóźnienie, ale trwałej awarii nie usuwa. Następnym krokiem byłby circuit breaker.

== Lista kontrolna

#tabela(
  [Weryfikacja względem listy kontrolnej z zajęć nr 9],
  table(
    columns: (1.4fr, 1.6fr),
    align: (left, left),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Kryterium*], [*Stan*],
    [Każdy blok P1–P5 ma opisany wynik], [rozdziały 2–7, każdy z liczbami i wnioskiem],
    [Wyniki reprodukowalne z samego sprawozdania], [polecenia w dodatku, ziarna generatorów podane, zależności w `uv.lock`],
    [Ten sam wariant SUT i te same dane], [wariant C, logika `API.py` bez zmian od 10.10.2026],
    [Repozytorium zawiera kod, testy i CI], [tak; dodany job `tests/lab8`, README zaktualizowane],
    [Każdy członek zespołu zna całość], [przygotowanie do zajęć nr 10],
  ),
)

#heading(numbering: none)[Dodatek: reprodukcja wyników]

Wszystkie polecenia wykonuje się z katalogu głównego repozytorium po `uv sync`.

#tabela(
  [Polecenia odtwarzające wyniki],
  text(size: 9pt, table(
    columns: (0.7fr, 1.8fr, 1.3fr),
    align: (left, left, left),
    fill: (_, y) => if y == 0 { naglowek-tabeli },
    [*Blok*], [*Polecenie*], [*Oczekiwany wynik*],
    [Baseline], [`uv run python api_calls.py`], [awarie w wywołaniach 13, 26, 29],
    [Pokrycie], [`uv run pytest`], [45 passed, 6 xfailed, gałęzie 99,2%],
    [Mutacje], [`uv run pytest --gremlins`], [75 mutantów, 63 zabite, 84%],
    [Black-box], [`uv run pytest --override-ini="addopts=" tests/functional-black-box`], [8 passed, 6 xfailed],
    [Rozbieżności], [to samo z `--runxfail`], [6 failed],
    [Niefunkcjonalne], [`uv run pytest --override-ini="addopts=" tests/lab5`], [2 passed],
    [Statyczna], [`uv run radon cc API.py -s -a`, `uv run pylint API.py`, `uv run flake8 API.py`], [A (2,76); 8,58/10; 9 uwag],
    [Model wzrostu], [`uv run python scripts/dopasuj_goel_okumoto.py`], [$N$ = 48,4, $b$ = 0,0196],
    [Odporność], [`uv run pytest --override-ini="addopts=" tests/lab8`], [3 passed],
    [Demo], [`uv run python scripts/demo_odpornosc.py`], [naiwny pada, retry: saldo 900],
  )),
)
