# Docker Hub Deployment Adımları

## 🐳 Docker Hub'a Push Etme

### 1. Docker Hub'a Giriş Yapın
```bash
docker login
# Kullanıcı adı ve şifrenizi girin
```

### 2. Image'ı Tag'leyin
```bash
# YOUR_USERNAME yerine Docker Hub kullanıcı adınızı yazın
docker tag plane-production:latest YOUR_USERNAME/plane-production:latest
```

### 3. Docker Hub'a Push Edin
```bash
docker push YOUR_USERNAME/plane-production:latest
```

## 🚀 Sunucuda Kurulum

### 1. Sunucuya Bağlanın
```bash
ssh user@216.9.225.117
```

### 2. Deployment Scriptini Kopyalayın
```bash
# Lokal makinenizden
scp server-deploy.sh user@216.9.225.117:/home/user/
```

### 3. Sunucuda Çalıştırın
```bash
# Sunucuda
chmod +x server-deploy.sh
./server-deploy.sh
```

### 4. Menüden "7" Seçin (Tam Deployment)
- Docker Hub bilgilerinizi girin
- Otomatik olarak image çekilir ve çalıştırılır

## 🔧 Manuel Docker Run Komutu

Eğer script kullanmak istemiyorsanız:

```bash
# Docker Hub'dan çek
docker pull YOUR_USERNAME/plane-production:latest

# Container'ı çalıştır
docker run -d \
  --name plane-production \
  --restart unless-stopped \
  -p 8082:8082 \
  -p 4430:4430 \
  -v plane-data:/app/plane-app \
  YOUR_USERNAME/plane-production:latest
```

## 🌐 Erişim

- **HTTP**: http://216.9.225.117:8082
- **HTTPS**: https://216.9.225.117:4430

## 🛠️ Yönetim Komutları

```bash
# Container durumunu kontrol et
docker ps

# Logları görüntüle
docker logs plane-production

# Container'ı durdur
docker stop plane-production

# Container'ı yeniden başlat
docker restart plane-production

# Container'ı sil
docker rm plane-production
```

## 📋 Gereksinimler

- Docker 20.10+
- 4GB+ RAM
- 10GB+ Disk alanı
- Port 8082 ve 4430 açık
