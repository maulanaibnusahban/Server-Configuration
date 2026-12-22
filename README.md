# UAS Sistem Operasi — Server Deployment

## Identitas Mahasiswa

- Nama: Maulana Ibnu Sahban
- NIM: A11.2025.16509
- Universitas: Universitas Dian Nuswantoro

## Deskripsi

Dokumentasi deployment dan hardening Ubuntu Server
untuk proyek UAS Sistem Operasi.

## Network

- Server: Ubuntu 24.04 LTS
- Host-Only IP: 192.168.165.9/24
- Domain: maulana.local

## Layanan Server

- BIND9 DNS Server
- Nginx Web Server
- MySQL Database
- Node.js Express Backend
- vsftpd FTP Server
- Postfix SMTP Server
- Dovecot IMAP Server
- Roundcube Webmail
- UFW Firewall
- Fail2ban
- SSH Key Authentication
- Automated Database Backup

## Domain

| Domain | Layanan |
|---|---|
| maulana.local | Frontend |
| admin.maulana.local | Panel Admin |
| mail.maulana.local | Mail Server |
| webmail.maulana.local | Roundcube |

## Keamanan

- Firewall berbasis kebutuhan layanan
- Pembatasan akses Host-Only
- SSH Public Key Authentication
- Fail2ban untuk SSH
- Pembatasan pengguna FTP dan Mail
- Backup database menggunakan Cron

Seluruh kredensial pada repository ini telah disamarkan.
