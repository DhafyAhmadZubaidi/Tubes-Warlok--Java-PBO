# Graph Report - Tubes-Warlok--Java-PBO  (2027-01-03)

## Corpus Check
- 43 files · ~26,701 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 32 file(s) not represented in the graph (top: .jsp 19, .xml 6, (none) 3)
- WARNING: 32 of 90 files seen (36%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 657 nodes · 2441 edges · 24 communities (6 shown, 18 thin omitted)
- Extraction: 63% EXTRACTED · 37% INFERRED · 0% AMBIGUOUS · INFERRED: 893 edges (avg confidence: 0.84)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `664bb254`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- ValidasiException
- javax.servlet.http.HttpServletRequest
- JDBC
- Store
- User
- FormatUtil
- Produk
- KonsumenUser
- WarlokThemeController
- .mapCartRow
- Ulasan
- UlasanDAO
- java.sql.Timestamp
- StokMonitor

## God Nodes (most connected - your core abstractions)
1. `Store` - 108 edges
2. `User` - 95 edges
3. `JDBC` - 85 edges
4. `Produk` - 77 edges
5. `Ulasan` - 61 edges
6. `Reservasi` - 58 edges
7. `ValidasiException` - 41 edges
8. `CartItem` - 37 edges
9. `ReservasiDAO` - 36 edges
10. `BaseWarlokServlet` - 25 edges

## Surprising Connections (you probably didn't know these)
- `Endpoint REST JSON Backend API` --references--> `WarlokApiClient`  [INFERRED]
  README.md → web/assets/js/warlok-oop.js
- `Ringkasan Pemenuhan 13 Kriteria Rubrik PBO` --references--> `BaseWarlokServlet`  [INFERRED]
  docs/UML_dan_Rubrik_PBO.md → src/java/controller/BaseWarlokServlet.java
- `Ringkasan Pemenuhan 13 Kriteria Rubrik PBO` --references--> `ApiServlet`  [INFERRED]
  docs/UML_dan_Rubrik_PBO.md → src/java/controller/ApiServlet.java
- `Ringkasan Pemenuhan 13 Kriteria Rubrik PBO` --references--> `JsonSerializable`  [INFERRED]
  docs/UML_dan_Rubrik_PBO.md → src/java/model/JsonSerializable.java
- `Ringkasan Pemenuhan 13 Kriteria Rubrik PBO` --references--> `StokMonitor`  [INFERRED]
  docs/UML_dan_Rubrik_PBO.md → src/java/model/StokMonitor.java

## Import Cycles
- None detected.

## Communities (24 total, 18 thin omitted)

### Community 0 - "ValidasiException"
Cohesion: 0.06
Nodes (7): AksesDitolakException, StokTidakCukupException, ValidasiException, WarlokException, UserFactory, FileUploadUtil, JsonUtil

### Community 1 - "javax.servlet.http.HttpServletRequest"
Cohesion: 0.13
Nodes (7): AdminServlet, ApiServlet, AuthServlet, BaseWarlokServlet, KonsumenServlet, MerchantServlet, WarlokService

### Community 2 - "JDBC"
Cohesion: 0.06
Nodes (3): JDBC, ReservasiDAO, Reservasi

### Community 3 - "Store"
Cohesion: 0.06
Nodes (4): JamOperasional, JsonSerializable, KoordinatPeta, Store

### Community 4 - "User"
Cohesion: 0.06
Nodes (7): StoreDAO, UserDAO, AdminUser, MerchantUser, User, PasswordUtil, WarlokSmokeTest

### Community 8 - "WarlokThemeController"
Cohesion: 0.08
Nodes (11): Dokumentasi UML & Pemetaan Rubrik PBO — WarlokPBO, Ringkasan Pemenuhan 13 Kriteria Rubrik PBO, Cara Clone & Edit di Branch Masing-Masing, Cara Menjalankan di Apache NetBeans, Daftar Akun Default (`PBO_warlok`), Endpoint REST JSON Backend API, Pembagian Branch Tim (Kolaborasi GitHub), Pembagian Role & Fitur (+3 more)

## Knowledge Gaps
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Store` connect `Store` to `ValidasiException`, `javax.servlet.http.HttpServletRequest`, `JDBC`, `User`, `Produk`, `.mapCartRow`, `.addToCartValidated`, `Ulasan`, `java.sql.Timestamp`?**
  _High betweenness centrality (0.206) - this node is a cross-community bridge._
- **Should `ValidasiException` be split into smaller, more focused modules?**
  _Cohesion score 0.061153174140943505 - nodes in this community are weakly interconnected._
- **Why does `User` connect `User` to `ValidasiException`, `javax.servlet.http.HttpServletRequest`, `JDBC`, `Store`, `FormatUtil`, `KonsumenUser`, `.addToCartValidated`, `Ulasan`, `java.sql.Timestamp`?**
  _High betweenness centrality (0.171) - this node is a cross-community bridge._
- **Should `javax.servlet.http.HttpServletRequest` be split into smaller, more focused modules?**
  _Cohesion score 0.1336842105263158 - nodes in this community are weakly interconnected._
- **Why does `Produk` connect `Produk` to `ValidasiException`, `javax.servlet.http.HttpServletRequest`, `JDBC`, `Store`, `User`, `FormatUtil`, `.mapCartRow`, `.addToCartValidated`, `Ulasan`, `java.sql.Timestamp`, `StokMonitor`?**
  _High betweenness centrality (0.123) - this node is a cross-community bridge._
- **Should `JDBC` be split into smaller, more focused modules?**
  _Cohesion score 0.05526675786593707 - nodes in this community are weakly interconnected._
- **Should `Store` be split into smaller, more focused modules?**
  _Cohesion score 0.06155950752393981 - nodes in this community are weakly interconnected._