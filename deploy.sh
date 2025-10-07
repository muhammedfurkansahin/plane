#!/bin/bash

# Plane Production Deployment Script
# Bu script Plane'i production sunucusuna deploy eder

set -e

# Renkli çıktı için
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logo
echo -e "${BLUE}"
echo "  ____  _            ____  _                           "
echo " |  _ \| |          / ___|| |_ __ _ _ __   ___ ___     "
echo " | |_) | |  _____   \___ \| __/ _\` | '_ \ / __/ _ \    "
echo " |  __/| | |_____|   ___) | || (_| | | | | (_|  __/    "
echo " |_|   |_|          |____/ \__\__,_|_| |_|\___\___|    "
echo -e "${NC}"
echo -e "${GREEN}Plane Production Deployment${NC}"
echo "==============================="

# Fonksiyonlar
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Sunucu bilgilerini al
get_server_info() {
    echo "Sunucu bilgilerini girin:"
    read -p "Sunucu IP adresi: " SERVER_IP
    read -p "SSH kullanıcı adı: " SSH_USER
    read -p "SSH port (varsayılan: 22): " SSH_PORT
    SSH_PORT=${SSH_PORT:-22}
    
    if [ -z "$SERVER_IP" ] || [ -z "$SSH_USER" ]; then
        print_error "Sunucu IP ve kullanıcı adı zorunludur!"
        exit 1
    fi
    
    print_success "Sunucu bilgileri alındı: $SSH_USER@$SERVER_IP:$SSH_PORT"
}

# SSH bağlantısını test et
test_ssh_connection() {
    print_info "SSH bağlantısı test ediliyor..."
    
    if ssh -o ConnectTimeout=10 -o BatchMode=yes -p $SSH_PORT $SSH_USER@$SERVER_IP exit 2>/dev/null; then
        print_success "SSH bağlantısı başarılı"
    else
        print_error "SSH bağlantısı başarısız! Lütfen SSH anahtarlarınızı kontrol edin."
        exit 1
    fi
}

# Sunucuda gerekli paketleri yükle
install_requirements() {
    print_info "Sunucuda gerekli paketler yükleniyor..."
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << 'EOF'
        # Docker yükle
        if ! command -v docker &> /dev/null; then
            curl -fsSL https://get.docker.com | sh -
            sudo usermod -aG docker $USER
        fi
        
        # Docker Compose yükle
        if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
            sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
            sudo chmod +x /usr/local/bin/docker-compose
        fi
        
        # Gerekli klasörleri oluştur
        mkdir -p ~/plane-deployment
        cd ~/plane-deployment
        
        echo "Gerekli paketler yüklendi"
EOF
    
    print_success "Sunucuda gerekli paketler yüklendi"
}

# Dosyaları sunucuya kopyala
copy_files() {
    print_info "Dosyalar sunucuya kopyalanıyor..."
    
    # Geçici klasör oluştur
    TEMP_DIR=$(mktemp -d)
    
    # Gerekli dosyaları kopyala
    cp docker-compose.production.yml $TEMP_DIR/
    cp production.env $TEMP_DIR/
    cp setup.sh $TEMP_DIR/
    
    # Sunucuya kopyala
    scp -P $SSH_PORT -r $TEMP_DIR/* $SSH_USER@$SERVER_IP:~/plane-deployment/
    
    # Geçici klasörü temizle
    rm -rf $TEMP_DIR
    
    print_success "Dosyalar sunucuya kopyalandı"
}

# Sunucuda servisleri başlat
start_services() {
    print_info "Sunucuda Plane servisleri başlatılıyor..."
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << 'EOF'
        cd ~/plane-deployment
        
        # Docker Compose komutunu belirle
        if command -v docker-compose &> /dev/null; then
            COMPOSE_CMD="docker-compose"
        else
            COMPOSE_CMD="docker compose"
        fi
        
        # Servisleri başlat
        $COMPOSE_CMD --env-file production.env -f docker-compose.production.yml up -d
        
        if [ $? -eq 0 ]; then
            echo "Plane servisleri başarıyla başlatıldı!"
        else
            echo "Plane servisleri başlatılamadı!"
            exit 1
        fi
EOF
    
    print_success "Plane servisleri başlatıldı"
}

# Servis durumunu kontrol et
check_services() {
    print_info "Servis durumu kontrol ediliyor..."
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << 'EOF'
        cd ~/plane-deployment
        
        # Docker Compose komutunu belirle
        if command -v docker-compose &> /dev/null; then
            COMPOSE_CMD="docker-compose"
        else
            COMPOSE_CMD="docker compose"
        fi
        
        $COMPOSE_CMD --env-file production.env -f docker-compose.production.yml ps
EOF
}

# SSL sertifikası kurulumu
setup_ssl() {
    print_info "SSL sertifikası kurulumu için Let's Encrypt kullanılacak..."
    
    read -p "Domain adınızı girin (örn: plane.yourdomain.com): " DOMAIN_NAME
    
    if [ -z "$DOMAIN_NAME" ]; then
        print_warning "Domain adı girilmedi, SSL kurulumu atlanıyor"
        return
    fi
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << EOF
        # Certbot yükle
        sudo apt update
        sudo apt install -y certbot python3-certbot-nginx
        
        # SSL sertifikası al
        sudo certbot --nginx -d $DOMAIN_NAME --non-interactive --agree-tos --email admin@$DOMAIN_NAME
        
        echo "SSL sertifikası kuruldu: $DOMAIN_NAME"
EOF
    
    print_success "SSL sertifikası kuruldu: $DOMAIN_NAME"
}

# Nginx reverse proxy kurulumu
setup_nginx() {
    print_info "Nginx reverse proxy kurulumu..."
    
    read -p "Domain adınızı girin (örn: plane.yourdomain.com): " DOMAIN_NAME
    
    if [ -z "$DOMAIN_NAME" ]; then
        print_warning "Domain adı girilmedi, Nginx kurulumu atlanıyor"
        return
    fi
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << EOF
        # Nginx yükle
        sudo apt update
        sudo apt install -y nginx
        
        # Nginx konfigürasyonu oluştur
        sudo tee /etc/nginx/sites-available/plane << 'NGINX_EOF'
server {
    listen 80;
    server_name $DOMAIN_NAME;
    
    location / {
        proxy_pass http://localhost:80;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
NGINX_EOF
        
        # Site'ı etkinleştir
        sudo ln -s /etc/nginx/sites-available/plane /etc/nginx/sites-enabled/
        sudo nginx -t
        sudo systemctl restart nginx
        
        echo "Nginx reverse proxy kuruldu: $DOMAIN_NAME"
EOF
    
    print_success "Nginx reverse proxy kuruldu: $DOMAIN_NAME"
}

# Backup scripti oluştur
create_backup_script() {
    print_info "Backup scripti oluşturuluyor..."
    
    ssh -p $SSH_PORT $SSH_USER@$SERVER_IP << 'EOF'
        cat > ~/plane-deployment/backup.sh << 'BACKUP_EOF'
#!/bin/bash

# Plane Backup Script
BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

# Database backup
docker exec plane-db-prod pg_dump -U plane_user plane_prod > "$BACKUP_DIR/plane_db_backup.sql"

# Redis backup
docker exec plane-redis-prod redis-cli BGSAVE
docker cp plane-redis-prod:/data/dump.rdb "$BACKUP_DIR/redis_backup.rdb"

echo "Backup tamamlandı: $BACKUP_DIR"
BACKUP_EOF
        
        chmod +x ~/plane-deployment/backup.sh
        echo "Backup scripti oluşturuldu"
EOF
    
    print_success "Backup scripti oluşturuldu"
}

# Ana menü
show_menu() {
    echo ""
    echo "Plane Production Deployment"
    echo "==========================="
    echo "1) Sunucu Bilgilerini Al"
    echo "2) SSH Bağlantısını Test Et"
    echo "3) Gerekli Paketleri Yükle"
    echo "4) Dosyaları Kopyala"
    echo "5) Servisleri Başlat"
    echo "6) Servis Durumunu Kontrol Et"
    echo "7) Nginx Reverse Proxy Kur"
    echo "8) SSL Sertifikası Kur"
    echo "9) Backup Scripti Oluştur"
    echo "10) Tam Deployment (3-9)"
    echo "11) Çıkış"
    echo ""
}

# Ana döngü
main() {
    while true; do
        show_menu
        read -p "Seçiminizi yapın (1-11): " choice
        
        case $choice in
            1)
                get_server_info
                ;;
            2)
                test_ssh_connection
                ;;
            3)
                install_requirements
                ;;
            4)
                copy_files
                ;;
            5)
                start_services
                ;;
            6)
                check_services
                ;;
            7)
                setup_nginx
                ;;
            8)
                setup_ssl
                ;;
            9)
                create_backup_script
                ;;
            10)
                install_requirements
                copy_files
                start_services
                setup_nginx
                setup_ssl
                create_backup_script
                print_success "Tam deployment tamamlandı!"
                ;;
            11)
                print_info "Çıkılıyor..."
                exit 0
                ;;
            *)
                print_error "Geçersiz seçim. Lütfen 1-11 arası bir sayı girin."
                ;;
        esac
        
        echo ""
        read -p "Devam etmek için Enter'a basın..."
    done
}

# Script'i çalıştır
main "$@"
