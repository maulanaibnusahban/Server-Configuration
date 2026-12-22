# UAS Sistem Operasi — Server Deployment & Hardening

Dokumentasi konfigurasi, deployment, dan hardening Ubuntu Server untuk proyek UAS Sistem Operasi, sebagai pengembangan infrastruktur aplikasi SEMNASTI yang dibangun pada UTS.

Repository ini berisi konfigurasi jaringan, DNS, web server, database, FTP, mail server, webmail, keamanan server, dan backup database otomatis.

## 1. Identitas Mahasiswa

| Keterangan | Informasi |
|---|---|
| Nama | Maulana Ibnu Sahban |
| NIM | A11.2025.16509 |
| Program Studi | S1 Teknik Informatika |
| Fakultas | Ilmu Komputer |
| Universitas | Universitas Dian Nuswantoro |
| Mata Kuliah | Sistem Operasi |

## 2. Lingkungan Server

| Komponen | Konfigurasi |
|---|---|
| Sistem Operasi | Ubuntu Server 24.04 LTS |
| Hostname | maulana |
| Host-Only Interface | enp0s3 |
| Host-Only IP | 192.168.165.9/24 |
| Network Address | 192.168.165.0/24 |
| NAT Interface | enp0s8 |
| Domain Lokal | maulana.local |
| DNS Server | BIND9 |
| Web Server | Nginx |
| Database | MySQL |
| Backend | Node.js dan Express |
| Frontend | React dan Vite |
| Mail Server | Postfix dan Dovecot |
| Webmail | Roundcube |
| FTP Server | vsftpd |
| Firewall | UFW |
| Brute-force Protection | Fail2ban |
| Remote Access | SSH Key Authentication |
| Database Backup | mysqldump dan Cron |

Interface NAT digunakan sementara untuk instalasi paket. Pengujian layanan dilakukan melalui jaringan Host-Only.

## 3. Domain dan Subdomain

| Domain | Layanan | Lokasi Aplikasi |
|---|---|---|
| maulana.local | Website Frontend | `/var/www/maulana.local/frontend/dist` |
| www.maulana.local | Alias Website Utama | `/var/www/maulana.local/frontend/dist` |
| admin.maulana.local | Panel Admin | `/var/www/maulana.local/admin/dist` |
| mail.maulana.local | Mail Server | Postfix SMTP |
| webmail.maulana.local | Roundcube Webmail | `/var/lib/roundcube` |

Endpoint `/api/` pada website utama dan panel admin menggunakan reverse proxy Nginx menuju backend Express pada `127.0.0.1:3000`.

## 4. Arsitektur Sistem

```mermaid
flowchart TD
    HOST["PC Host — Windows"]
    NETWORK["Host-Only Network<br/>192.168.165.0/24"]
    FW["UFW Firewall"]
    DNS["BIND9 DNS Server"]
    SSH["OpenSSH + Fail2ban"]
    FTP["vsftpd FTP Server"]
    NG["Nginx Web Server"]
    FE["React Frontend"]
    AD["React Admin"]
    API["Express Backend<br/>Port 3000"]
    DB["MySQL Database<br/>Port 3306"]
    RC["Roundcube + PHP-FPM"]
    SMTP["Postfix SMTP<br/>Port 25"]
    IMAP["Dovecot IMAP<br/>Port 143"]
    MAIL["Maildir"]
    CRON["Cron + mysqldump"]
    BACKUP["/var/backups/mysql/"]

    HOST --> NETWORK
    NETWORK --> FW

    FW --> DNS
    FW --> SSH
    FW --> FTP
    FW --> NG

    NG --> FE
    NG --> AD
    NG --> API
    API --> DB

    NG --> RC
    RC --> SMTP
    RC --> IMAP
    SMTP --> MAIL
    IMAP --> MAIL

    CRON --> DB
    CRON --> BACKUP
```

## 5. Struktur Repository

```text
Server-Configuration/
├── README.md
├── .gitignore
├── configs/
│   ├── network/
│   ├── dns/
│   ├── nginx/
│   ├── mysql/
│   ├── ftp/
│   ├── mail/
│   ├── security/
│   └── systemd/
└── scripts/
    ├── backup-db.sh
    └── crontab.txt
```

## 6. Lokasi File Konfigurasi

Repository ini menyimpan salinan file konfigurasi server.

Kolom **Lokasi Server** menunjukkan lokasi konfigurasi asli pada Ubuntu Server, sedangkan kolom **File Repository** menunjukkan lokasi salinan konfigurasi pada GitHub.

### 6.1 Network Configuration

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Network Configuration | `/etc/netplan/50-cloud-init.yaml` | [50-cloud-init.yaml](configs/network/50-cloud-init.yaml) |

Perintah pemeriksaan:

```bash
ip -br a
ip route
sudo netplan get
```

### 6.2 DNS Server — BIND9

BIND9 digunakan sebagai DNS Server lokal untuk menerjemahkan domain dan subdomain menjadi alamat IP server.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Local Zone | `/etc/bind/named.conf.local` | [named.conf.local](configs/dns/named.conf.local) |
| DNS Options | `/etc/bind/named.conf.options` | [named.conf.options](configs/dns/named.conf.options) |
| DNS Zone Record | `/etc/bind/db.maulana.local` | [db.maulana.local](configs/dns/db.maulana.local) |

DNS record yang digunakan:

| Record | Type | Value |
|---|---|---|
| @ | A | 192.168.165.9 |
| www | A | 192.168.165.9 |
| admin | A | 192.168.165.9 |
| mail | A | 192.168.165.9 |
| webmail | A | 192.168.165.9 |
| @ | MX | 10 mail.maulana.local. |

Perintah pemeriksaan:

```bash
sudo systemctl status bind9
sudo named-checkconf
sudo named-checkzone maulana.local /etc/bind/db.maulana.local
```

Pengujian DNS:

```bash
nslookup maulana.local 192.168.165.9
nslookup admin.maulana.local 192.168.165.9
nslookup webmail.maulana.local 192.168.165.9
```

### 6.3 Web Server — Nginx

Nginx digunakan untuk melayani website frontend, panel admin, Roundcube Webmail, serta reverse proxy menuju backend Express.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Nginx Main Configuration | `/etc/nginx/nginx.conf` | [nginx.conf](configs/nginx/nginx.conf) |
| Main Website | `/etc/nginx/sites-available/maulana.local` | [maulana.local](configs/nginx/maulana.local) |
| Admin Website | `/etc/nginx/sites-available/admin.maulana.local` | [admin.maulana.local](configs/nginx/admin.maulana.local) |
| Mail Domain | `/etc/nginx/sites-available/mail.maulana.local` | [mail.maulana.local](configs/nginx/mail.maulana.local) |
| Webmail Domain | `/etc/nginx/sites-available/webmail.maulana.local` | [webmail.maulana.local](configs/nginx/webmail.maulana.local) |

Virtual host yang aktif berada pada:

```text
/etc/nginx/sites-enabled/
```

Lokasi log Nginx:

```text
/var/log/nginx/
```

Perintah pemeriksaan:

```bash
sudo nginx -t
sudo systemctl status nginx
```

Menerapkan perubahan konfigurasi:

```bash
sudo systemctl reload nginx
```

### 6.4 Database Server — MySQL

MySQL digunakan sebagai database aplikasi SEMNASTI. Koneksi database dibatasi pada localhost dan tidak dibuka langsung ke jaringan luar.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| MySQL Main Configuration | `/etc/mysql/my.cnf` | [my.cnf](configs/mysql/my.cnf) |
| MySQL Server | `/etc/mysql/mysql.conf.d/mysqld.cnf` | [mysqld.cnf](configs/mysql/mysqld.cnf) |

| Parameter | Value |
|---|---|
| Database | db_so_app |
| Host | 127.0.0.1 |
| Port | 3306 |

Perintah pemeriksaan:

```bash
sudo systemctl status mysql
sudo mysql -e "SHOW DATABASES;"
sudo mysql -e "SHOW TABLES FROM db_so_app;"
```

### 6.5 Backend Service — Express

Backend Express dijalankan sebagai service systemd agar dapat berjalan otomatis saat server dinyalakan.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Backend Service | `/etc/systemd/system/backend-so.service` | [backend-so.service](configs/systemd/backend-so.service) |

| Parameter | Value |
|---|---|
| Service Name | backend-so |
| Working Directory | `/var/www/maulana.local/backend` |
| Port | 3000 |
| Runtime | Node.js |
| Framework | Express |

Lokasi environment variable:

```text
/var/www/maulana.local/backend/.env
```

File `.env` asli tidak disertakan dalam repository karena mengandung informasi sensitif.

Perintah administrasi:

```bash
sudo systemctl status backend-so
sudo systemctl restart backend-so
sudo systemctl stop backend-so
sudo systemctl start backend-so
```

Monitoring log:

```bash
sudo journalctl -u backend-so -f
```

### 6.6 FTP Server — vsftpd

vsftpd digunakan untuk transfer file aplikasi melalui jaringan Host-Only menggunakan FTP Client seperti WinSCP.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| FTP Configuration | `/etc/vsftpd.conf` | [vsftpd.conf](configs/ftp/vsftpd.conf) |
| FTP User List | `/etc/vsftpd.userlist` | [vsftpd.userlist](configs/ftp/vsftpd.userlist) |

| Parameter | Value |
|---|---|
| FTP Server | 192.168.165.9 |
| FTP Port | 21 |
| FTP User | ftpuser |
| FTP Root Directory | `/var/www/maulana.local` |
| Chroot | Enabled |
| Passive Min Port | 50000 |
| Passive Max Port | 50100 |

Perintah pemeriksaan:

```bash
sudo systemctl status vsftpd
sudo grep -E '^pasv_' /etc/vsftpd.conf
```

Restart service:

```bash
sudo systemctl restart vsftpd
```

### 6.7 Mail Server — Postfix

Postfix digunakan sebagai SMTP Server untuk mengirim email antar pengguna pada domain internal `maulana.local`.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Postfix Main Configuration | `/etc/postfix/main.cf` | [postfix-main.cf](configs/mail/postfix-main.cf) |
| Postfix Service Configuration | `/etc/postfix/master.cf` | [postfix-master.cf](configs/mail/postfix-master.cf) |

| Parameter | Value |
|---|---|
| Mail Hostname | mail.maulana.local |
| Mail Domain | maulana.local |
| SMTP Port | 25 |
| Mailbox Format | Maildir |
| External Mail Delivery | Disabled |

Perintah pemeriksaan:

```bash
sudo systemctl status postfix
sudo postfix check
sudo postfix status
sudo postqueue -p
```

Monitoring log:

```bash
sudo journalctl -u postfix -f
```

### 6.8 IMAP Server — Dovecot

Dovecot digunakan untuk membaca dan menerima akses terhadap mailbox pengguna melalui protokol IMAP.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Dovecot Main Configuration | `/etc/dovecot/dovecot.conf` | [dovecot.conf](configs/mail/dovecot.conf) |
| Authentication | `/etc/dovecot/conf.d/10-auth.conf` | [10-auth.conf](configs/mail/10-auth.conf) |
| Mail Location | `/etc/dovecot/conf.d/10-mail.conf` | [10-mail.conf](configs/mail/10-mail.conf) |
| Service Configuration | `/etc/dovecot/conf.d/10-master.conf` | [10-master.conf](configs/mail/10-master.conf) |
| Email Allowlist | `/etc/dovecot/mailusers` | [mailusers](configs/mail/mailusers) |
| PAM Authentication | `/etc/pam.d/dovecot` | [pam-dovecot.conf](configs/mail/pam-dovecot.conf) |
| Effective Configuration | Output `sudo dovecot -n` | [dovecot-effective.txt](configs/mail/dovecot-effective.txt) |

Akun email internal:

| Username | Email | Mailbox |
|---|---|---|
| ani | ani@maulana.local | `/home/ani/Maildir/` |
| budi | budi@maulana.local | `/home/budi/Maildir/` |

Struktur penyimpanan email:

```text
Maildir/
├── new/
├── cur/
└── tmp/
```

Autentikasi menggunakan System Users dan PAM Allowlist. Pengguna email dibuat dengan shell `/usr/sbin/nologin` sehingga tidak dapat login shell secara normal.

Perintah pemeriksaan:

```bash
sudo systemctl status dovecot
sudo doveadm auth test ani
sudo doveadm auth test budi
```

Melihat email secara langsung:

```bash
sudo doveadm fetch -u ani text mailbox INBOX ALL
sudo doveadm fetch -u budi text mailbox INBOX ALL
```

### 6.9 Webmail — Roundcube

Roundcube digunakan sebagai webmail client untuk mengirim dan membaca email melalui browser.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Roundcube Configuration | `/etc/roundcube/config.inc.php` | [roundcube-config.example.php](configs/mail/roundcube-config.example.php) |
| Nginx Virtual Host | `/etc/nginx/sites-available/webmail.maulana.local` | [webmail.maulana.local](configs/nginx/webmail.maulana.local) |

| Parameter | Value |
|---|---|
| Webmail URL | http://webmail.maulana.local |
| Product Name | Maulana Webmail |
| Document Root | `/var/lib/roundcube` |
| IMAP Host | 127.0.0.1:143 |
| SMTP Host | 127.0.0.1:25 |
| Database | SQLite |
| PHP Version | PHP 8.3 |
| PHP-FPM Socket | `/run/php/php8.3-fpm.sock` |

File Roundcube dalam repository merupakan contoh konfigurasi yang telah menyamarkan informasi sensitif, bukan pengganti lengkap konfigurasi aktif.

Perintah pemeriksaan:

```bash
sudo systemctl status php8.3-fpm
sudo php -l /etc/roundcube/config.inc.php
```

### 6.10 Firewall — UFW

UFW digunakan untuk membatasi koneksi masuk berdasarkan port, interface, dan jaringan asal.

| Konfigurasi | Sumber pada Server | File Repository |
|---|---|---|
| Firewall Rules | Output `sudo ufw status verbose` | [ufw-rules.txt](configs/security/ufw-rules.txt) |
| Firewall Commands | Output `sudo ufw show added` | [ufw-commands.txt](configs/security/ufw-commands.txt) |

Default policy:

- Deny incoming
- Allow outgoing
- Akses layanan dibatasi pada interface Host-Only enp0s3.
- Source network: 192.168.165.0/24.

Port yang diperlukan untuk akses PC Host:

| Port | Protocol | Service |
|---|---|---|
| 21 | TCP | FTP Control |
| 22 | TCP | SSH |
| 53 | TCP/UDP | DNS |
| 80 | TCP | HTTP |
| 50000–50100 | TCP | FTP Passive Mode |

Layanan backend, MySQL, SMTP, dan IMAP digunakan melalui koneksi internal sesuai kebutuhan aplikasi.

> Catatan: snapshot aturan UFW sebelumnya masih mencantumkan port 40000–40100, sedangkan konfigurasi vsftpd menggunakan 50000–50100. Pastikan rentang port pada firewall aktif sudah disesuaikan dan perbarui snapshot UFW pada repository.

Perintah pemeriksaan:

```bash
sudo ufw status
sudo ufw status verbose
sudo ufw status numbered
sudo ss -tulnp
```

### 6.11 Brute-force Protection — Fail2ban

Fail2ban digunakan untuk mendeteksi percobaan autentikasi SSH yang gagal secara berulang dan melakukan pemblokiran sementara terhadap alamat IP sumber.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Fail2ban Jail | `/etc/fail2ban/jail.local` | [jail.local](configs/security/jail.local) |

| Parameter | Value |
|---|---|
| Jail | sshd |
| Max Retry | 3 |
| Find Time | 300 detik |
| Ban Time | 600 detik |
| Backend | systemd |
| Ban Action | ufw |

Perintah pemeriksaan:

```bash
sudo systemctl status fail2ban
sudo fail2ban-client status
sudo fail2ban-client status sshd
```

### 6.12 SSH Key Authentication

SSH menggunakan public key authentication dengan algoritma Ed25519. Autentikasi menggunakan password dinonaktifkan.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| SSH Hardening | `/etc/ssh/sshd_config.d/00-uas-hardening.conf` | [ssh-hardening.conf](configs/security/ssh-hardening.conf) |

Konfigurasi utama:

```conf
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
AuthenticationMethods publickey
```

Lokasi public key pada server:

```text
/home/maulana/.ssh/authorized_keys
```

Private key disimpan pada PC Host dan tidak dimasukkan ke repository.

SSH Config pada PC Host:

```ssh-config
Host so
    HostName 192.168.165.9
    User maulana
    Port 22
    IdentityFile ~/.ssh/maulana_uas
    IdentitiesOnly yes
```

Pengujian login menggunakan SSH Key:

```bash
ssh so
```

Pengujian login menggunakan password:

```bash
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no maulana@192.168.165.9
```

Hasil yang diharapkan:

```text
Permission denied (publickey).
```

Pemeriksaan konfigurasi SSH:

```bash
sudo sshd -t
sudo systemctl status ssh
sudo journalctl -u ssh -n 20
```

### 6.13 Automatic Database Backup

Backup database dilakukan menggunakan mysqldump, Bash Script, gzip, dan Cron.

| Konfigurasi | Lokasi Server | File Repository |
|---|---|---|
| Backup Script | `/usr/local/bin/backup-db.sh` | [backup-db.sh](scripts/backup-db.sh) |
| Cron Schedule | Output `sudo crontab -l` | [crontab.txt](scripts/crontab.txt) |
| Backup Directory | `/var/backups/mysql/` | Tidak disertakan |
| Backup Log | `/var/log/backup-db.log` | Tidak disertakan |

Jadwal backup:

```cron
0 2 * * * /usr/local/bin/backup-db.sh >> /var/log/backup-db.log 2>&1
```

Backup dilakukan setiap hari pukul 02.00 berdasarkan zona waktu server. Jika server sedang shutdown pada jadwal tersebut, Cron tidak menjalankan backup.

Alur backup:

```mermaid
flowchart TD
    A["Cron Scheduler"]
    B["backup-db.sh"]
    C["mysqldump"]
    D["MySQL Database — db_so_app"]
    E["Gzip Compression"]
    F["/var/backups/mysql/"]
    G["/var/log/backup-db.log"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    B --> G
```

Pengujian backup manual:

```bash
sudo /usr/local/bin/backup-db.sh
```

Periksa hasil backup:

```bash
sudo ls -lh /var/backups/mysql/
```

Periksa konfigurasi dan log Cron:

```bash
sudo crontab -l
sudo systemctl status cron
sudo cat /var/log/backup-db.log
```

## 7. Service Monitoring

Seluruh service utama dapat diperiksa menggunakan systemctl.

```bash
sudo systemctl status nginx
sudo systemctl status bind9
sudo systemctl status mysql
sudo systemctl status backend-so
sudo systemctl status vsftpd
sudo systemctl status postfix
sudo systemctl status dovecot
sudo systemctl status php8.3-fpm
sudo systemctl status ssh
sudo systemctl status fail2ban
sudo systemctl status cron
```

Periksa seluruh port yang sedang digunakan:

```bash
sudo ss -tulnp
```

Periksa penggunaan resource server:

```bash
htop
free -h
df -h
```

## 8. Security Implementation

Pengamanan yang diterapkan pada server:

- Firewall UFW dengan default deny incoming.
- Pembatasan akses melalui jaringan Host-Only.
- Perlindungan brute-force SSH menggunakan Fail2ban.
- SSH Public Key Authentication.
- Penonaktifan SSH Password Authentication.
- Pembatasan direktori FTP menggunakan chroot.
- Pemisahan akun administrator, FTP, dan email.
- Allowlist autentikasi pengguna email.
- Pembatasan akses MySQL dan Express pada localhost.
- Penonaktifan pengiriman email eksternal.
- Backup database otomatis dengan permission terbatas.

## 9. Testing Checklist

- [ ] DNS domain utama berhasil di-resolve.
- [ ] Subdomain admin dapat diakses.
- [ ] Frontend menampilkan data melalui backend.
- [ ] Panel admin dapat membaca database.
- [ ] FTP dapat melakukan upload dan download.
- [ ] Webmail dapat diakses melalui browser.
- [ ] Email internal berhasil dikirim dan diterima.
- [ ] Akun email dibatasi sesuai allowlist.
- [ ] UFW aktif dan membuka port yang diperlukan.
- [ ] Fail2ban aktif dengan jail SSH.
- [ ] Login SSH menggunakan password ditolak.
- [ ] Login SSH menggunakan public key berhasil.
- [ ] Backup database manual berhasil.
- [ ] Cron berhasil membuat backup otomatis.
- [ ] Seluruh layanan diuji melalui jaringan Host-Only.

## 10. Configuration Security

Repository ini hanya digunakan untuk menyimpan dokumentasi konfigurasi server.

Informasi berikut tidak boleh dimasukkan ke repository:

- Password akun Linux.
- Password MySQL.
- Personal Access Token GitHub.
- Private SSH Key.
- Passphrase SSH.
- File `.env` asli.
- File `/etc/shadow`.
- Roundcube encryption key asli.
- File backup database yang berisi data pengguna.

Informasi sensitif pada contoh konfigurasi diganti dengan placeholder:

```text
REDACTED
```

Seluruh perubahan berikutnya harus diperiksa sebelum melakukan commit dan push.

## 11. Deployment Notes

File pada repository merupakan salinan konfigurasi untuk dokumentasi dan referensi deployment.

Apabila digunakan pada server lain, sesuaikan terlebih dahulu:

- IP Address.
- Network Interface.
- Domain.
- Username.
- Lokasi aplikasi.
- Database credentials.
- File permissions.
- Versi software dan dependensi.

Lakukan backup file konfigurasi asli sebelum menerapkan perubahan, kemudian validasi setiap layanan.

## 12. Conclusion

Proyek ini merupakan pengembangan infrastruktur server lokal yang mengintegrasikan layanan DNS, Web Server, Database, FTP, Mail Server, Webmail, Security Hardening, serta Automated Database Backup.

Seluruh layanan dirancang untuk beroperasi pada jaringan Host-Only dan didokumentasikan menggunakan Git sebagai bukti implementasi sekaligus portofolio pengelolaan Linux Server.

---

**Maulana Ibnu Sahban**  
A11.2025.16509  
S1 Teknik Informatika  
Universitas Dian Nuswantoro

UAS Sistem Operasi — Server Deployment & Hardening
