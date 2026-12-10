# AlarmAPP v2

Termux (Android), Linux ve macOS üzerinde çalışan, sıfır harici çalışma zamanı gerektiren saf Bash komut satırı alarm uygulaması.

## Öne Çıkan Özellikler

- **Akıllı Müzik Keşfi:**
  - Platforma göre varsayılan klasörleri (Termux'ta `Music`, `Download`, `Alarms`, `Ringtones`, `Audio`; Linux/macOS'ta `XDG_MUSIC_DIR`, `~/Music`, `~/Müzik`, `~/Downloads`) **alt klasörleriyle birlikte** tarar ve sembolik bağlantıları tekilleştirir.
  - Yalnızca `.mp3` değil; `.mp3`, `.m4a`, `.flac`, `.ogg`, `.opus`, `.wav`, `.aac`, `.wma`, `.webm`, `.m4b`, `.aiff`, `.alac`, `.amr` formatlarını (büyük/küçük harf duyarsız) destekler.
  - Boşluk, tek tırnak ve Türkçe karakter içeren dosya adlarını güvenle işler.
  - Özel klasör (`-m`), belirli dosya veya YouTube/radyo URL'si (`-f`) desteği sunar (`yt-dlp` varsa YouTube/stream linklerini de oynatır).
- **Kesintisiz Yedek Alarm Tonu (Fallback):**
  - Hiç ses dosyası bulunamadığında, depolama izni verilmediğinde veya seçili dosya/URL çalma anında hata verdiğinde **mpv dahili sentetik alarm tonu** (ve `mpv` yoksa terminal zili/titreşim) devreye girer; uyanamama riskini ortadan kaldırır.
- **Esnek Zaman Biçimleri:**
  - Kısa saat yazımı (`alarm 07:30`, `alarm 8:5`), göreceli geri sayım (`alarm +30m`, `alarm +1h30m`, `alarm +45s`) ve eski kullanım (`alarm -s 08 -d 30`).
  - Hedef saat bugün geçtiyse otomatik olarak **ertesi güne** ayarlanır.
- **Modern Çalma Deneyimi:**
  - Tek satır canlı geri sayım (`HH:MM:SS`).
  - Kapatılana kadar döngüde çalma (istenirse `--no-loop`), **erteleme (snooze)**, **kademeli ses artırma (fade-in)**, ses seviyesi ayarı (`-v`), çalarken başka rastgele parçaya geçme (`[n]`).
  - Termux'ta otomatik `termux-wake-lock` (uyku modu koruması), `termux-vibrate` ve `termux-notification` desteği.
- **Kalıcı Ayarlar & Tanılama:**
  - `~/.config/alarmapp/config` üzerinden varsayılan klasör, ses seviyesi, erteleme ve fade ayarlarını kaydetme (`--save-config`).
  - `--scan` ile taranan klasörleri ve bulunan parçaları anında kontrol etme, `--test-sound` ile 5 saniyelik ses testi yapma.

## Kurulum

```bash
git clone https://github.com/fenokingtr/alarmAPP.git
cd alarmAPP
./install.sh
```

- **Termux:** `alarm` komutu `$PREFIX/bin` altına kurulur ve `mpv` eksikse otomatik kurulur.
- **Linux / macOS:** `alarm` komutu `~/.local/bin` altına kurulur (özel konum için `./install.sh --prefix /usr/local/bin`).
- Kaynak klasör artık **silinmez**.

### Kaldırma

```bash
./install.sh --uninstall
```

### Termux İçin Önemli İpucu

Android'deki müzik klasörlerinin (`Music`, `Download` vb.) Termux içinden görülebilmesi için kurulum sonrası bir kez şu komutu çalıştırıp depolama izni verin:

```bash
termux-setup-storage
```

Opsiyonel Termux paketleri (uyku modu koruması, titreşim ve bildirimler için):

```bash
pkg install termux-api
```

## Kullanım Örnekleri

```bash
# Saat 07:30'a alarm kur (rastgele müzik, kapatana kadar döngü)
alarm 07:30

# Tek haneli saat/dakika da çalışır (08:05)
alarm 8:5

# Eski kullanım (geriye dönük uyumlu)
alarm -s 08 -d 30

# 30 dakika sonrası için alarm kur
alarm +30m

# 1 saat 15 dakika sonrası için, %90 ses ve 10 sn fade-in ile kur
alarm +1h15m -v 90 --fade 10

# Özel müzik klasörü kullan ve varsayılan olarak kaydet
alarm -m /storage/emulated/0/Download --save-config

# Belirli bir dosya veya YouTube/radyo linki çal
alarm 08:00 -f ~/Music/favori.flac
alarm 08:00 -f "https://www.youtube.com/watch?v=..."

# Müzik yerine doğrudan dahili alarm tonunu kullan
alarm 07:00 --tone

# Taranan klasörleri ve bulunan ses dosyalarını kontrol et
alarm --scan

# Sesi 5 saniye test et
alarm --test-sound
```

## Alarm Çalarken Kontroller

| Tuş | İşlev |
| --- | --- |
| `s` | Alarmı ertele (varsayılan 5 dk, `-z` ile değiştirilebilir) |
| `n` | Kütüphaneden başka bir rastgele parçaya geç |
| `q` veya `Enter` | Alarmı kapat |

## Testler

Otomatik test paketini çalıştırmak için:

```bash
./tests/test_alarm.sh
```

## Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Ayrıntılar için [LICENSE](LICENSE) dosyasına bakın.
