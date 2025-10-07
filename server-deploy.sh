#!/bin/bash

# Plane Server Deployment Script
# Bu script Docker Hub'dan Plane'i çalıştırır

set -e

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

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Logo
echo -e "${BLUE}"
echo "  ____  _            ____  _                           "
echo " |  _ \| |          / ___|| |_ __ _ _ __   ___ ___     "
echo " | |_) | |  _____   \___ \| __/ _\` | '_ \ / __/ _ \    "
echo " |  __/| | |_____|   ___) | || (_| | | | | (_|  __/    "
echo " |_|   |_|          |____/ \__\__,_|_| |_|\___\___|    "
echo -e "${NC}"
echo -e "${GREEN}Plane Server Deployment${NC}"
echo "======================="

# Docker Hub bilgilerini al
get_docker_hub_info() {
    echo "Docker Hub bilgilerini girin:"
    read -p "Docker Hub kullanıcı adınız (varsayılan: mfurkansahin): " DOCKER_USERNAME
    DOCKER_USERNAME=${DOCKER_USERNAME:-mfurkansahin}
    read -p "Image adı (varsayılan: plane-production): " IMAGE_NAME
    IMAGE_NAME=${IMAGE_NAME:-plane-production}
    read -p "Tag (varsayılan: latest): " IMAGE_TAG
    IMAGE_TAG=${IMAGE_TAG:-latest}
    
    if [ -z "$DOCKER_USERNAME" ]; then
        print_error "Docker Hub kullanıcı adı zorunludur!"
        exit 1
    fi
    
    FULL_IMAGE_NAME="$DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"
    print_success "Image adı: $FULL_IMAGE_NAME"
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

# Eski container'ları temizle
cleanup_old_containers() {
    print_info "Eski container'lar temizleniyor..."
    
    # Eski plane container'larını durdur ve sil
    docker stop plane-production 2>/dev/null || true
    docker rm plane-production 2>/dev/null || true
    
    print_success "Eski container'lar temizlendi"
}

# Docker image'ı çek
pull_image() {
    print_info "Docker image çekiliyor..."
    
    docker pull $FULL_IMAGE_NAME
    
    if [ $? -eq 0 ]; then
        print_success "Docker image başarıyla çekildi"
    else
        print_error "Docker image çekilemedi!"
        exit 1
    fi
}

# Container'ı çalıştır
run_container() {
    print_info "Plane container'ı başlatılıyor..."
    
    docker run -d \
        --name plane-production \
        --restart unless-stopped \
        -p 8082:8082 \
        -p 4430:4430 \
        -v plane-data:/app/plane-app \
        $FULL_IMAGE_NAME
    
    if [ $? -eq 0 ]; then
        print_success "Plane container'ı başarıyla başlatıldı!"
    else
        print_error "Plane container'ı başlatılamadı!"
        exit 1
    fi
}

# Durum kontrolü
check_status() {
    print_info "Container durumu kontrol ediliyor..."
    
    sleep 10
    
    if docker ps | grep -q plane-production; then
        print_success "Plane container'ı çalışıyor!"
        print_info "Erişim URL'leri:"
        print_info "  HTTP:  http://216.9.225.117:8082"
        print_info "  HTTPS: https://216.9.225.117:4430"
    else
        print_error "Plane container'ı çalışmıyor!"
        docker logs plane-production
        exit 1
    fi
}

# Logları göster
show_logs() {
    print_info "Container logları:"
    docker logs plane-production --tail=20
}

# Container'ı durdur
stop_container() {
    print_info "Plane container'ı durduruluyor..."
    docker stop plane-production
    print_success "Container durduruldu"
}

# Container'ı yeniden başlat
restart_container() {
    print_info "Plane container'ı yeniden başlatılıyor..."
    docker restart plane-production
    print_success "Container yeniden başlatıldı"
}

# Ana menü
show_menu() {
    echo ""
    echo "Plane Server Management"
    echo "====================="
    echo "1) Docker Hub Bilgilerini Al"
    echo "2) Container'ı Başlat"
    echo "3) Container Durumunu Kontrol Et"
    echo "4) Logları Göster"
    echo "5) Container'ı Durdur"
    echo "6) Container'ı Yeniden Başlat"
    echo "7) Tam Deployment (1-2-3)"
    echo "8) Çıkış"
    echo ""
}

# Ana döngü
main() {
    while true; do
        show_menu
        read -p "Seçiminizi yapın (1-8): " choice
        
        case $choice in
            1)
                get_docker_hub_info
                ;;
            2)
                check_docker
                cleanup_old_containers
                pull_image
                run_container
                check_status
                ;;
            3)
                check_status
                ;;
            4)
                show_logs
                ;;
            5)
                stop_container
                ;;
            6)
                restart_container
                ;;
            7)
                get_docker_hub_info
                check_docker
                cleanup_old_containers
                pull_image
                run_container
                check_status
                print_success "Plane başarıyla deploy edildi!"
                ;;
            8)
                print_info "Çıkılıyor..."
                exit 0
                ;;
            *)
                print_error "Geçersiz seçim. Lütfen 1-8 arası bir sayı girin."
                ;;
        esac
        
        echo ""
        read -p "Devam etmek için Enter'a basın..."
    done
}

# Script'i çalıştır
main "$@"
