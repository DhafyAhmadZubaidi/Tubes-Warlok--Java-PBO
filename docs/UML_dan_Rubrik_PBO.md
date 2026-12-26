# Dokumentasi UML & Pemetaan Rubrik PBO — WarlokPBO

Lihat file PlantUML `WarlokPBO_UML.puml` pada folder `docs/` ini untuk mengimpor Class Diagram ke PlantUML, StarUML, atau draw.io.

## Ringkasan Pemenuhan 13 Kriteria Rubrik PBO

1. **Kelas dan Objek (1 poin)**: `Store`, `Produk`, `Reservasi`, `CartItem`, `Ulasan`, `JamOperasional`, `KoordinatPeta`, `AdminUser`, `KonsumenUser`, `MerchantUser`.
2. **Enkapsulasi (2 poin)**: Seluruh atribut `private`/`protected` dengan getter dan setter publik.
3. **Class Relationship (2 poin)**:
   - *Composition*: `Store` memiliki `JamOperasional` dan `KoordinatPeta`.
   - *Aggregation*: `Store` memiliki `List<Produk>` & `List<Ulasan>`; `KonsumenUser` memiliki `List<CartItem>`.
   - *Association*: `Reservasi` berasosiasi dengan `User`, `Store`, dan `Produk`.
4. **Inheritance (2 poin)**: `BaseEntity` -> `User` -> (`AdminUser`, `KonsumenUser`, `MerchantUser`), `BaseEntity` -> (`Store`, `Produk`, `CartItem`, `Reservasi`, `Ulasan`), `WarlokException` -> (`ValidasiException`, `StokTidakCukupException`, `AksesDitolakException`), `BaseWarlokServlet` -> 5 Servlet.
5. **Abstract Class atau Interface (2 poin)**: Abstract class (`BaseEntity`, `User`, `BaseWarlokServlet`) & Interface (`StokMonitor`, `JsonSerializable`, `CrudRepository<T>`).
6. **Polymorphism (2 poin)**: Method Overriding (`getDashboardPath()`, `getRoleLabel()`, `getDisplayGreeting()`, `validasi()`, `toJson()`) & Method Overloading (`hitungJarakMeter()`, `executeScalarInt()`).
7. **Static and Collection (2 poin)**: Static (`Produk.generateSKU()`, `Reservasi.generateKodeReservasi()`, `UserFactory.createByRole()`, `PasswordUtil`, `KoordinatPeta.hitungHaversineMeter()`) & Collection (`ArrayList`, `LinkedHashMap`, `LinkedHashSet`, `HashMap`).
8. **Exceptions (1 poin)**: Custom exception hierarchy pada paket `exception` dengan `throws` dan `try-catch-finally`.
9. **Menggambar UML (1 poin)**: Tersedia di `docs/WarlokPBO_UML.puml`.
10. **Paradigma Clean Architecture / MVC (5 poin)**: Pemisahan `config`, `model`, `exception`, `dao`, `service`, `controller`, dan `WEB-INF/views`.
11. **GUI Web (5 poin)**: JSP + Tailwind CSS + Leaflet.js + Dark Mode + Accessibility Font Scaling + 2-Step Verification Modal.
12. **JDBC / Database (3 poin)**: JDBC murni ke MySQL `PBO_warlok` dengan `PreparedStatement` dan transaksi atomik `commit()`/`rollback()`.
13. **Backend APIs + JS OOP (+2 poin)**: `ApiServlet` (`/api/*`) + ES6 Classes `WarlokApiClient` & `WarlokThemeController` (`web/assets/js/warlok-oop.js`).
