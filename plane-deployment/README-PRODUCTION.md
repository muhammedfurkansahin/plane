# Plane Production Deployment

Bu paket, Plane state management sistemini production sunucusuna kurmak için hazırlanmıştır.

## 🚀 Hızlı Kurulum

### Sunucuya Kurulum

1. **Dosyaları sunucuya kopyalayın:**
```bash
# Deployment paketini sunucuya kopyalayın
scp plane-deployment.tar.gz user@216.9.225.117:/home/user/
```

2. **Sunucuda açın ve kurun:**
```bash
# Sunucuda
cd /home/user
tar -xzf plane-deployment.tar.gz
cd plane-deployment
chmod +x deploy.sh
./deploy.sh
```

### Tek Komutla Kurulum

```bash
# Docker run ile tek komutla kurulum
docker run -d \
  --name plane-production \
  -p 8082:80 \
  -p 4430:443 \
  -v plane-data:/app/plane-app \
  plane-production:latest
```

## 📋 Sistem Gereksinimleri

- **Docker**: 20.10+
- **Docker Compose**: 2.0+
- **RAM**: Minimum 4GB
- **Disk**: Minimum 10GB
- **CPU**: Minimum 2 core

## 🌐 Erişim Bilgileri

- **HTTP**: http://216.9.225.117:8082
- **HTTPS**: https://216.9.225.117:4430
- **Admin Panel**: http://216.9.225.117:8082/admin

## 🔧 Konfigürasyon

### Port Yapılandırması
- **HTTP Port**: 8082 (80 yerine)
- **HTTPS Port**: 4430 (443 yerine)
- **Internal Ports**: 3000-3003 (Plane servisleri)

### Environment Değişkenleri
```env
WEB_URL=http://216.9.225.117:8082
LISTEN_HTTP_PORT=8082
LISTEN_HTTPS_PORT=4430
```

## 🐳 Docker Servisleri

### Ana Servisler
- **plane-proxy**: Reverse proxy (Caddy)
- **plane-web**: Frontend uygulaması
- **plane-api**: Backend API
- **plane-worker**: Background worker
- **plane-beat-worker**: Scheduled tasks
- **plane-space**: Space servisi
- **plane-live**: Real-time servisi
- **plane-admin**: Admin paneli

### Destek Servisleri
- **plane-db**: PostgreSQL veritabanı
- **plane-redis**: Redis cache
- **plane-mq**: RabbitMQ message queue
- **plane-minio**: MinIO object storage

## 🛠️ Yönetim Komutları

### Servisleri Başlat
```bash
docker-compose --env-file plane.env -f docker-compose.production.yml up -d
```

### Servisleri Durdur
```bash
docker-compose --env-file plane.env -f docker-compose.production.yml down
```

### Servis Durumunu Kontrol Et
```bash
docker-compose --env-file plane.env -f docker-compose.production.yml ps
```

### Logları Görüntüle
```bash
docker-compose --env-file plane.env -f docker-compose.production.yml logs -f
```

## 🔒 Güvenlik

### Production Ortamı İçin
1. **Güçlü şifreler** kullanın
2. **SECRET_KEY**'i güvenli tutun
3. **Firewall** kurallarını yapılandırın
4. **SSL sertifikası** kullanın
5. **Regular backup** alın

### Güvenlik Ayarları
```bash
# Firewall kuralları
ufw allow 8082/tcp
ufw allow 4430/tcp
ufw deny 80/tcp
ufw deny 443/tcp
```

## 📊 Monitoring

### Health Check
```bash
# Servis durumunu kontrol et
curl -f http://216.9.225.117:8082/health

# Tüm servislerin durumu
docker-compose ps
```

### Log Kontrolü
```bash
# Tüm servislerin logları
docker-compose logs

# Belirli bir servis
docker-compose logs plane-api
```

## 🚨 Troubleshooting

### Yaygın Sorunlar

1. **Port çakışması**: 
```bash
# Port kullanımını kontrol et
lsof -i :8082
lsof -i :4430
```

2. **Docker permission**: 
```bash
sudo usermod -aG docker $USER
```

3. **Memory yetersizliği**: 
```bash
# Docker memory limitini artır
docker system prune -a
```

### Log Kontrolü
```bash
# Hata logları
docker-compose logs | grep ERROR

# API servis logları
docker-compose logs plane-api --tail=50
```

## 📚 Ek Kaynaklar

- [Plane Documentation](https://docs.plane.so/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Redis Documentation](https://redis.io/documentation)

## 📞 Destek

Sorunlarınız için:
- GitHub Issues
- Email: support@yourdomain.com
- Documentation: [docs.yourdomain.com](https://docs.yourdomain.com)

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.
