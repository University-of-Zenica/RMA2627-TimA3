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

## Preduslovi za pokretanje

* [.NET 10 SDK](https://dotnet.microsoft.com/download)
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (konfigurisan za Android i Web)
* [Docker Desktop](https://www.docker.com/products/docker-desktop/) (ili lokalni PostgreSQL 16+)
* Git

---

## Upute za lokalno pokretanje

### 1. Kloniranje repozitorija
```bash
git clone https://github.com/University-of-Zenica/RMA2627-TimA3.git
cd RMA2627-TimA3
```

### 2. Pokretanje baze podataka (PostgreSQL)
U root folderu projekta pokrenuti Docker kontejner:
```bash
docker compose up -d
```
Podrazumijevani lokalni parametri iz `docker-compose.yml`:
* **Host:** `localhost`
* **Port:** `5432`
* **Baza:** `gorivoba`
* **Korisnik / Lozinka:** `gorivoba` / `gorivoba`

### 3. Pokretanje C# Backenda
```bash
cd backend
dotnet restore
dotnet build
dotnet run --project src/GorivoBA.Api
```
*(Napomena: API ključeve za Google Routes/Places i `cijenegoriva.ba` postaviti lokalno u `appsettings.Development.json` ili putem User Secrets — nikada ih ne commitovati u repozitorij.)*

### 4. Pokretanje Flutter aplikacije
```bash
cd mobile
flutter pub get
flutter run -d chrome      # Za pokretanje Web verzije
# ili
flutter run                # Za pokretanje na povezanom Android uređaju/emulatoru
```

---

## Git workflow tima

* **`main`** — stabilna grana (spajanje isključivo putem Pull Requesta).
* **`develop`** — integracijska razvojna grana.
* **`feature/<modul>-<opis>`** — radne grane za pojedinačne zadatke (npr. `feature/prices-filtering`, `feature/trips-route-calc`).
* Svaki član tima radi sa svog GitHub naloga kroz redovne, smislene commitove i code review prije spajanja izmjena.