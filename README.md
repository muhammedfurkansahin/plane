# Plane State Management

Bu proje, Plane state management sistemini Docker container'ları olarak çalıştırmak ve production sunucusuna deploy etmek için hazırlanmıştır.

## 🚀 Özellikler

- **Docker Compose** ile kolay kurulum
- **Production ready** konfigürasyon
- **SSL sertifikası** desteği
- **Nginx reverse proxy** entegrasyonu
- **Otomatik backup** sistemi
- **Health check** mekanizması

## 📋 Gereksinimler

- Docker ve Docker Compose
- Linux/Unix işletim sistemi
- SSH erişimi (production deployment için)
- Domain adı (SSL için)

## 🛠️ Kurulum

### 1. Lokal Geliştirme Ortamı

```bash
# Projeyi klonlayın
git clone <repository-url>
cd plane

# Kurulum scriptini çalıştırın
chmod +x setup.sh
./setup.sh
```

### 2. Production Deployment

```bash
# Deployment scriptini çalıştırın
chmod +x deploy.sh
./deploy.sh
```

## 📁 Proje Yapısı

```
plane/
├── docker-compose.yml          # Geliştirme ortamı için
├── docker-compose.production.yml # Production ortamı için
├── plane.env                   # Geliştirme environment
├── production.env              # Production environment
├── setup.sh                    # Lokal kurulum scripti
├── build-docker-image.sh       # Docker image build scripti
├── deploy.sh                   # Production deployment scripti
└── README.md                   # Bu dosya
```

## ⚙️ Konfigürasyon

### Environment Değişkenleri

#### Geliştirme Ortamı (`plane.env`)

```env
# Database
POSTGRES_DB=plane
POSTGRES_USER=plane
POSTGRES_PASSWORD=plane_password_change_me

# Application
SECRET_KEY=your_secret_key_change_me
WEB_URL=http://localhost:8080
CORS_ALLOWED_ORIGINS=http://localhost:8080

# Server
LISTEN_HTTP_PORT=8080
LISTEN_HTTPS_PORT=4430
```

#### Production Ortamı (`production.env`)

```env
# Database
POSTGRES_DB=plane_prod
POSTGRES_USER=plane_user
POSTGRES_PASSWORD=secure_password_change_me

# Application
SECRET_KEY=your_production_secret_key_change_me
WEB_URL=https://your-domain.com
CORS_ALLOWED_ORIGINS=https://your-domain.com

# Server
LISTEN_HTTP_PORT=80
LISTEN_HTTPS_PORT=443

# Email (Optional)
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USERNAME=your-email@gmail.com
EMAIL_PASSWORD=your-app-password
EMAIL_FROM=noreply@your-domain.com
```

## 🐳 Docker Servisleri

### Ana Servisler

- **plane-db**: PostgreSQL veritabanı
- **plane-redis**: Redis cache
- **plane-backend**: Plane backend API
- **plane-frontend**: Plane frontend uygulaması
- **plane-space**: Plane space servisi

### Port Yapılandırması

- **Backend**: 8000 (internal)
- **Frontend**: 3000 (internal)
- **Space**: 9000 (internal)
- **HTTP**: 80 (external)
- **HTTPS**: 443 (external)

## 🔧 Kullanım

### Lokal Geliştirme

```bash
# Servisleri başlat
./setup.sh
# Menüden "1" seçin

# Servisleri durdur
./setup.sh
# Menüden "2" seçin

# Logları görüntüle
./setup.sh
# Menüden "4" seçin
```

### Production Deployment

```bash
# Tam deployment
./deploy.sh
# Menüden "10" seçin

# Sadece servisleri başlat
./deploy.sh
# Menüden "5" seçin
```

### Docker Image Build

```bash
# Docker image build et
./build-docker-image.sh
# Menüden "3" seçin

# Registry'ye push et
./build-docker-image.sh
# Menüden "4" seçin
```

## 🔒 Güvenlik

### Production Ortamı İçin

1. **Güçlü şifreler** kullanın
2. **SECRET_KEY**'i güvenli tutun
3. **Firewall** kurallarını yapılandırın
4. **SSL sertifikası** kullanın
5. **Regular backup** alın

### Environment Değişkenleri

```bash
# Güvenli şifre oluştur
openssl rand -base64 32

# SECRET_KEY oluştur
openssl rand -hex 32
```

## 📊 Monitoring

### Health Check

```bash
# Servis durumunu kontrol et
docker-compose ps

# Logları görüntüle
docker-compose logs -f

# Belirli bir servisin logları
docker-compose logs -f plane-backend
```

### Backup

```bash
# Manuel backup
./setup.sh
# Menüden "5" seçin

# Production backup
ssh user@server "cd ~/plane-deployment && ./backup.sh"
```

## 🚨 Troubleshooting

### Yaygın Sorunlar

1. **Port çakışması**: `plane.env` dosyasında port değiştirin
2. **Docker permission**: `sudo usermod -aG docker $USER`
3. **SSL sorunları**: Domain DNS ayarlarını kontrol edin
4. **Database bağlantı**: PostgreSQL servisinin çalıştığını kontrol edin

### Log Kontrolü

```bash
# Tüm servislerin logları
docker-compose logs

# Sadece hata logları
docker-compose logs | grep ERROR

# Belirli bir servis
docker-compose logs plane-backend
```

## 📚 Ek Kaynaklar

- [Plane Documentation](https://docs.plane.so/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Redis Documentation](https://redis.io/documentation)

## 🤝 Katkıda Bulunma

1. Fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit edin (`git commit -m 'Add amazing feature'`)
4. Push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 📞 Destek

Sorunlarınız için:
- GitHub Issues
- Email: support@yourdomain.com
- Documentation: [docs.yourdomain.com](https://docs.yourdomain.com)
