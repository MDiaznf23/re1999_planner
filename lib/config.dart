/// Alamat web planner (Kornblume Planner versi kamu di GitHub Pages).
/// Data di web ini update otomatis tiap hari, jadi app tidak perlu update APK
/// untuk mendapat arcanist baru.
const plannerBaseUrl = 'https://mdiaznf23.github.io/kornblume_planner_json_data/';

/// URL yang dibuka di tab Planner. `app=1` mengaktifkan tombol
/// "Tambahkan ke Planner", `energi` dipakai untuk perkiraan total hari,
/// `lang` membuat web memakai bahasa yang sama dengan app.
String plannerUrl({required int energi, String bahasa = 'id'}) =>
    '$plannerBaseUrl?app=1&energi=$energi&lang=$bahasa';
