# GorivoBA — Pametni sistem za praćenje cijena goriva i planiranje ruta

Semestralni projekat iz predmeta **Razvoj mobilnih aplikacija** na Politehničkom fakultetu Univerziteta u Zenici (akademska 2026/2027. godina).

## Tim A3 (RMA2627-TimA3)
* **Dženan Kazazović**
* **Aldin Ismić**
* **Semin Šehić**

**Predmetni nastavnik:** v.prof.dr. Esad Kadušić  
**Repozitorij:** [University-of-Zenica/RMA2627-TimA3](https://github.com/University-of-Zenica/RMA2627-TimA3)

---

## O projektu

**GorivoBA** je mobilna i web aplikacija sa centralizovanim REST API backendom namijenjena vozačima u Bosni i Hercegovini i regiji. Sistem objedinjuje pregled aktuelnih cijena goriva, interaktivnu mapu benzinskih pumpi, pametno planiranje višednevnih putovanja, preporuku najisplativije lokacije za točenje goriva uzimajući u obzir potrošnju vozila i odstupanje od rute, te direktorij dodatnih proizvoda na pumpama.

### Glavne funkcionalnosti
1. **Praćenje cijena goriva** — pregled, filtriranje i sortiranje cijena po vrsti i kategoriji derivata te odabranom gradu/lokaciji.
2. **Benzinske pumpe** — poslovni profili pumpi sa opisom, adresom, radnim vremenom i aktuelnom ponudom goriva.
3. **Map View + Google Navigation** — prikaz svih benzinskih pumpi u odabranom gradu na interaktivnoj mapi uz direktno pokretanje navigacije.
4. **Route Calculation** — planiranje višednevnih putovanja sa prijedlogom optimalnih ruta i etapa.
5. **Recommended (Optimalna lokacija za točenje)** — izračun najisplativije pumpe na osnovu cijene goriva, količine točenja, potrošnje vozila i dodatne kilometraže.
6. **Direktorij proizvoda** — pregled proizvoda po kategorijama, korpa i kreiranje narudžbi.

---

## Tehnološki stack

* **Backend:** C# / .NET 10 (ASP.NET Core Web API, Clean Architecture)
* **Baza podataka:** PostgreSQL (Entity Framework Core)
* **Frontend:** Flutter (Dart) — ciljano za **Android** i **Web**
* **Vanjski servisi (kroz adapter sloj):**
  * Cijene goriva u BiH: `cijenegoriva.ba` (uz fallback na seed i ručni unos)
  * Rute i lokacije (EU / regija): Google Routes API & Google Places API
* **Kontejnerizacija:** Docker & Docker Compose

---

## Struktura repozitorija

```text
GorivoBA/
├── backend/
│   ├── GorivoBA.sln
│   ├── src/
│   │   ├── GorivoBA.Api/            # REST kontroleri, konfiguracija, middleware
│   │   ├── GorivoBA.Application/    # Poslovna logika, servisi, interfejsi, DTO modeli
│   │   ├── GorivoBA.Domain/         # Entiteti i vrijednosni objekti (bez vanjskih ovisnosti)
│   │   └── GorivoBA.Infrastructure/ # EF Core (PostgreSQL), adapteri za vanjske API-je, background jobovi
│   └── tests/
│       └── GorivoBA.Tests/          # Unit i integracijski testovi
├── mobile/                          # Flutter aplikacija (Android & Web)
│   └── lib/
│       ├── app/                     # Konfiguracija aplikacije, rute, tema
│       ├── core/                    # Mrežni sloj, konstante, obrada grešaka
│       ├── shared/                  # Zajednički modeli i UI komponente
│       └── features/                # Funkcionalni moduli (auth, prices, stations, map, trips, recommended, products, cart)
├── docs/
│   ├── pismeni-rad/                 # Poglavlja projektnog zadatka
│   └── tehnicke-biljeske/           # API ugovor, dijagrami i arhitekturne odluke
├── docker-compose.yml               # Lokalna PostgreSQL instanca
├── .gitignore
└── README.md
```

---

## Pokretanje od nule

Ovaj dio je pisan za osobu koja na računaru **nema ništa** od alata potrebnih za GorivoBA. Koraci su za **Windows**. Nakon instalacije svakog alata zatvorite i ponovo otvorite terminal (PowerShell), inače nove komande neće biti prepoznate.

Za rad trebaju tri stvari odjednom:
1. PostgreSQL baza u Dockeru
2. C# backend na `http://localhost:5225`
3. Flutter klijent (Chrome ili Android emulator)

Backend mora biti pokrenut **prije** Flutter aplikacije.

### 1. Instalacija Git-a

1. Otvorite [https://git-scm.com/download/win](https://git-scm.com/download/win) i preuzmite instalaciju.
2. Pokrenite instalaciju i ostavite ponuđene opcije (uključujući Git u PATH).
3. Otvorite novi PowerShell i provjerite:

```powershell
git --version
```

Ako vidite broj verzije, Git je spreman.

### 2. Instalacija .NET 10 SDK

Backend je pisan za **.NET 10**. Runtime sam nije dovoljan — treba SDK.

1. Otvorite [https://dotnet.microsoft.com/download/dotnet/10.0](https://dotnet.microsoft.com/download/dotnet/10.0).
2. Preuzmite **SDK** (ne samo Runtime) za Windows x64.
3. Instalirajte, zatvorite terminal i u novom PowerShellu provjerite:

```powershell
dotnet --version
```

Očekivani početak verzije je `10.`.

### 3. Instalacija Docker Desktopa

Baza se ne instalira ručno. Docker pokreće PostgreSQL u kontejneru.

1. Otvorite [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/) i preuzmite Docker Desktop za Windows.
2. Ako instalacija zatraži WSL 2, prihvatite i restartujte računar ako to zatraži.
3. Pokrenite **Docker Desktop** i sačekajte da status bude spreman (Engine running).
4. U novom PowerShellu provjerite:

```powershell
docker --version
docker compose version
```

Docker Desktop mora ostati uključen dok radite na projektu.

### 4. Instalacija Flutter SDK-a (Android i Web)

1. Otvorite [https://docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows).
2. Preuzmite Flutter SDK ZIP i raspakujte ga npr. u `C:\src\flutter`. **Nemojte** ga stavljati u `C:\Program Files`.
3. Dodajte `C:\src\flutter\bin` u korisnički PATH:
   * Windows pretraga → „Edit the system environment variables“
   * Environment Variables → Path → Edit → New
   * Unesite putanju do `bin` foldera Fluttera
4. Otvorite novi PowerShell i pokrenite:

```powershell
flutter --version
flutter config --enable-web
flutter doctor
```

`flutter doctor` treba da prijavi Flutter i Chrome. Ako Chrome nije instaliran, instalirajte ga sa [https://www.google.com/chrome/](https://www.google.com/chrome/).

#### Android emulator (opcionalno, ako ne koristite samo Web)

1. Instalirajte [Android Studio](https://developer.android.com/studio).
2. U Android Studio: **More Actions → SDK Manager** i instalirajte Android SDK, SDK Platform i Android Emulator.
3. U **Device Manager** kreirajte emulator (npr. Pixel) i pokrenite ga.
4. Prihvatite licence:

```powershell
flutter doctor --android-licenses
flutter doctor
```

Na Androidu aplikacija zove backend preko `http://10.0.2.2:5225` (to je localhost računara iz emulatora). Zato emulator radi samo dok je backend pokrenut na istom računaru.

### 5. Preuzimanje projekta

```powershell
git clone https://github.com/University-of-Zenica/RMA2627-TimA3.git
cd RMA2627-TimA3
```

Ako već imate folder projekta na disku, samo uđite u njega, npr.:

```powershell
cd C:\Users\DZENAN\Desktop\GorivoBA
```

Sve naredne komande kreću iz **root foldera** projekta (tamo gdje su `README.md` i `docker-compose.yml`), osim ako nije drugačije napisano.

### 6. Pokretanje baze podataka (PostgreSQL)

Provjerite da je Docker Desktop pokrenut, zatim u root folderu:

```powershell
docker compose up -d
```

Prvi put Docker skida sliku `postgres:16`, što može potrajati. Provjera:

```powershell
docker compose ps
```

Kontejner `gorivoba-postgres` treba biti u stanju `running`.

Lokalni parametri:
* **Host:** `localhost`
* **Port na računaru:** `5433` (namjerno, jer `5432` često već zauzima lokalni PostgreSQL)
* **Baza:** `gorivoba`
* **Korisnik / Lozinka:** `gorivoba` / `gorivoba`

Ovi podaci su već upisani u `backend/src/GorivoBA.Api/appsettings.Development.json`. Ne treba ih mijenjati za lokalni rad.

Zaustavljanje baze kasnije:

```powershell
docker compose stop
```

### 7. Google Maps ključ (User Secrets)

Za rute, pretragu mjesta i geokodiranje backend koristi Google Maps Platform. Ključ **ne ide** u Git, README ni `appsettings`. Čuva se lokalno preko .NET User Secrets.

Ključ dobija osoba kojoj je namijenjen. U naredbi ispod ostaje samo hint:

```powershell
cd backend\src\GorivoBA.Api
dotnet user-secrets set "GoogleMaps:ApiKey" "ovdje-ide-google-maps-kljuc-koji-ste-dobili"
dotnet user-secrets list
cd ..\..\..
```

`dotnet user-secrets list` treba da ispiše `GoogleMaps:ApiKey` sa vrijednošću koju ste unijeli.

Napomene:
* Javni API `cijenegoriva.ba` ne traži ključ.
* Ako ključ nije postavljen, backend se i dalje pokreće, ali Google rute i Places prelaze na lokalni fallback.
* Ključ nikada ne šaljite u commit, screenshot ni chat grupe.

### 8. Pokretanje C# backenda

Otvorite **poseban** PowerShell prozor, uđite u root projekta i pokrenite:

```powershell
cd backend
dotnet restore
dotnet build
dotnet run --project src/GorivoBA.Api
```

Pri prvom pokretanju u Development okruženju API sam primijeni EF migracije i upiše početne podatke (gradovi, pumpe, demo korisnik).

Ostavite ovaj prozor otvoren. Uspješno pokretanje izgleda otprilike ovako:
* API sluša na `http://localhost:5225`
* dokumentacija: [http://localhost:5225/scalar](http://localhost:5225/scalar)

Demo prijava nakon seeda:
* **Email:** `demo@gorivoba.ba`
* **Lozinka:** `demo`

Možete se i registrovati novim nalogom iz aplikacije.

### 9. Pokretanje Flutter aplikacije

Otvorite **treći** PowerShell prozor, u root projekta:

```powershell
cd mobile
flutter pub get
```

**Web (Chrome):**

```powershell
flutter run -d chrome
```

**Android emulator** (emulator mora biti već upaljen):

```powershell
flutter devices
flutter run
```

Ako je ponuđeno više uređaja, izaberite emulator ili Chrome.

Aplikacija prvo otvara prijavu. Bez pokrenutog backenda prijava i podaci neće raditi.

### 10. Brza provjera da sve radi

1. `docker compose ps` pokazuje `gorivoba-postgres`.
2. [http://localhost:5225/scalar](http://localhost:5225/scalar) se otvara u browseru.
3. Flutter se otvara na ekranu prijave.
4. Prijava sa `demo@gorivoba.ba` / `demo` vodi na cijene.

### Česti problemi

| Problem | Šta uraditi |
|---|---|
| `git`, `dotnet`, `flutter` ili `docker` nije prepoznat | Zatvorite terminal, provjerite PATH, otvorite novi PowerShell. |
| Docker: cannot connect to the engine | Pokrenite Docker Desktop i sačekajte da Engine bude running. |
| Port `5433` zauzet | Ugasite drugi kontejner ili proces na tom portu, pa ponovo `docker compose up -d`. |
| Backend: connection refused prema bazi | Baza nije dignuta ili nije na portu `5433`. Pokrenite korak 6. |
| Flutter: nije moguće spojiti se na API | Backend nije pokrenut, ili nije na `http://localhost:5225`. |
| Android emulator ne vidi API | Backend mora raditi na istom računaru; emulator koristi `10.0.2.2`, ne `localhost`. |
| Google rute ne rade | Provjerite User Secrets iz koraka 7 i restartujte backend. |

### Gašenje

1. U Flutter terminalu pritisnite `q`.
2. U backend terminalu pritisnite `Ctrl+C`.
3. Po želji: `docker compose stop`.

Sljedeći put dovoljno je: Docker Desktop → `docker compose up -d` → backend → Flutter. Instalacije iz koraka 1–4 rade se samo jednom.

---

## Git workflow tima

* **`main`** — stabilna grana (spajanje isključivo putem Pull Requesta).
* **`develop`** — integracijska razvojna grana.
* **`feature/<modul>-<opis>`** — radne grane za pojedinačne zadatke (npr. `feature/prices-filtering`, `feature/trips-route-calc`).
* Svaki član tima radi sa svog GitHub naloga kroz redovne, smislene commitove i code review prije spajanja izmjena.