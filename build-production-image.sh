#!/bin/bash

# Plane Production Docker Image Build Script
# Bu script Plane'i production için tek image halinde build eder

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
echo -e "${GREEN}Plane Production Image Builder${NC}"
echo "=================================="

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

# Docker image build et
build_image() {
    print_info "Plane Production Docker image build ediliyor..."
    
    # Image tag'i belirle
    IMAGE_TAG="plane-production:latest"
    
    # Docker build
    docker build -t $IMAGE_TAG .
    
    if [ $? -eq 0 ]; then
        print_success "Docker image başarıyla build edildi: $IMAGE_TAG"
    else
        print_error "Docker image build edilemedi!"
        exit 1
    fi
}

# Image'ı tar dosyası olarak kaydet
save_image() {
    print_info "Docker image tar dosyası olarak kaydediliyor..."
    
    IMAGE_TAG="plane-production:latest"
    TAR_FILE="plane-production.tar"
    
    docker save -o $TAR_FILE $IMAGE_TAG
    
    if [ $? -eq 0 ]; then
        print_success "Docker image tar dosyası oluşturuldu: $TAR_FILE"
        print_info "Dosya boyutu: $(du -h $TAR_FILE | cut -f1)"
    else
        print_error "Docker image tar dosyası oluşturulamadı!"
        exit 1
    fi
}

# Deployment paketi oluştur
create_deployment_package() {
    print_info "Deployment paketi oluşturuluyor..."
    
    PACKAGE_DIR="plane-deployment"
    mkdir -p $PACKAGE_DIR
    
    # Gerekli dosyaları kopyala
    cp docker-compose.production.yml $PACKAGE_DIR/
    cp production.env $PACKAGE_DIR/plane.env
    cp start-plane.sh $PACKAGE_DIR/
    cp plane-production.tar $PACKAGE_DIR/
    
    # Deployment scripti oluştur
    cat > $PACKAGE_DIR/deploy.sh << 'EOF'
#!/bin/bash

# Plane Production Deployment Script
set -e

echo "Plane Production Deployment başlatılıyor..."

# Docker image'ı yükle
echo "Docker image yükleniyor..."
docker load -i plane-production.tar

# Servisleri başlat
echo "Plane servisleri başlatılıyor..."
chmod +x start-plane.sh
./start-plane.sh

echo "Plane Production başarıyla kuruldu!"
echo "Erişim URL'leri:"
echo "  HTTP:  http://216.9.225.117:8082"
echo "  HTTPS: https://216.9.225.117:4430"
EOF
    
    chmod +x $PACKAGE_DIR/deploy.sh
    
    # Paketi sıkıştır
    tar -czf plane-deployment.tar.gz $PACKAGE_DIR/
    
    print_success "Deployment paketi oluşturuldu: plane-deployment.tar.gz"
    print_info "Bu dosyayı sunucunuza kopyalayıp açabilirsiniz"
}

# Ana menü
show_menu() {
    echo ""
    echo "Plane Production Image Builder"
    echo "============================="
    echo "1) Docker Image Build Et"
    echo "2) Image'ı Tar Dosyası Olarak Kaydet"
    echo "3) Deployment Paketi Oluştur"
    echo "4) Tümünü Yap (1-3)"
    echo "5) Çıkış"
    echo ""
}

# Ana döngü
main() {
    # Ön kontroller
    check_docker
    
    while true; do
        show_menu
        read -p "Seçiminizi yapın (1-5): " choice
        
        case $choice in
            1)
                build_image
                ;;
            2)
                save_image
                ;;
            3)
                create_deployment_package
                ;;
            4)
                build_image
                save_image
                create_deployment_package
                print_success "Tüm işlemler tamamlandı!"
                ;;
            5)
                print_info "Çıkılıyor..."
                exit 0
                ;;
            *)
                print_error "Geçersiz seçim. Lütfen 1-5 arası bir sayı girin."
                ;;
        esac
        
        echo ""
        read -p "Devam etmek için Enter'a basın..."
    done
}

# Script'i çalıştır
main "$@"
