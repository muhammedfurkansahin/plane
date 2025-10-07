#!/bin/bash

# Plane Production Deployment Package Creator
# Bu script Plane'i production sunucusuna kurmak için paket oluşturur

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
echo -e "${GREEN}Plane Deployment Package Creator${NC}"
echo "====================================="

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

# Deployment paketi oluştur
create_deployment_package() {
    print_info "Plane deployment paketi oluşturuluyor..."
    
    PACKAGE_DIR="plane-deployment"
    rm -rf $PACKAGE_DIR
    mkdir -p $PACKAGE_DIR
    
    # Gerekli dosyaları kopyala
    cp docker-compose.production.yml $PACKAGE_DIR/
    cp production.env $PACKAGE_DIR/plane.env
    cp start-plane.sh $PACKAGE_DIR/
    cp test-deployment.sh $PACKAGE_DIR/
    cp README-PRODUCTION.md $PACKAGE_DIR/
    
    # Deployment scripti oluştur
    cat > $PACKAGE_DIR/deploy.sh << 'EOF'
#!/bin/bash

# Plane Production Deployment Script
set -e

echo "=========================================="
echo "  ____  _            ____  _             "
echo " |  _ \| |          / ___|| |_ __ _ _ __  "
echo " | |_) | |  _____   \___ \| __/ _\` | '_ \ "
echo " |  __/| | |_____|   ___) | || (_| | | | |"
echo " |_|   |_|          |____/ \__\__,_|_| |_|"
echo "=========================================="
echo "Plane Production Deployment"
echo "=========================="

# Renkli çıktı için
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Docker kontrolü
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker yüklü değil. Lütfen Docker'ı yükleyin."
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        print_error "Docker çalışmıyor. Lütfen Docker'ı başlatın."
        exit 1
    fi
    
    print_success "Docker kontrolü başarılı"
}

# Docker Compose kontrolü
check_docker_compose() {
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose yüklü değil. Lütfen Docker Compose'u yükleyin."
        exit 1
    fi
    
    print_success "Docker Compose kontrolü başarılı"
}

# Servisleri başlat
start_services() {
    print_info "Plane servisleri başlatılıyor..."
    
    # Docker Compose komutunu belirle
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    # Servisleri başlat
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml up -d
    
    if [ $? -eq 0 ]; then
        print_success "Servisler başarıyla başlatıldı!"
        print_info "Plane'e erişim için: http://216.9.225.117:8082"
        print_info "HTTPS erişim için: https://216.9.225.117:4430"
    else
        print_error "Servisler başlatılamadı!"
        exit 1
    fi
}

# Ana fonksiyon
main() {
    print_info "Plane Production Deployment başlatılıyor..."
    
    # Ön kontroller
    check_docker
    check_docker_compose
    
    # Servisleri başlat
    start_services
    
    print_success "Plane Production başarıyla kuruldu!"
    echo ""
    print_info "Erişim URL'leri:"
    print_info "  HTTP:  http://216.9.225.117:8082"
    print_info "  HTTPS: https://216.9.225.117:4430"
    print_info "  Admin: http://216.9.225.117:8082/admin"
    echo ""
    print_info "Yönetim komutları:"
    print_info "  Durum kontrolü: docker-compose ps"
    print_info "  Logları görüntüle: docker-compose logs -f"
    print_info "  Servisleri durdur: docker-compose down"
}

# Script'i çalıştır
main "$@"
EOF
    
    chmod +x $PACKAGE_DIR/deploy.sh
    
    # Paketi sıkıştır
    tar -czf plane-deployment.tar.gz $PACKAGE_DIR/
    
    print_success "Deployment paketi oluşturuldu: plane-deployment.tar.gz"
    print_info "Dosya boyutu: $(du -h plane-deployment.tar.gz | cut -f1)"
    
    # Paket içeriğini göster
    print_info "Paket içeriği:"
    tar -tzf plane-deployment.tar.gz | head -20
}

# Ana fonksiyon
main() {
    print_info "Plane deployment paketi oluşturuluyor..."
    
    create_deployment_package
    
    print_success "Deployment paketi hazır!"
    print_info "Sunucunuza kurulum için:"
    print_info "1. plane-deployment.tar.gz dosyasını sunucunuza kopyalayın"
    print_info "2. tar -xzf plane-deployment.tar.gz"
    print_info "3. cd plane-deployment"
    print_info "4. ./deploy.sh"
}

# Script'i çalıştır
main "$@"
