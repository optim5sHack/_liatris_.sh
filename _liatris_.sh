#!/bin/bash

YELLOW='\033[1;33m'
NC='\033[0m'
clear

# ----------------------------------------------------------------
# ACTUALIZO SISTEMA
# ----------------------------------------------------------------
echo -e "${YELLOW}Actualizar sistema: ${NC}"
read -p "¿Quieres actualizar sistema? (s/n): " respuestasistemaactualizado

if [[ "$respuestasistemaactualizado" =~ ^[sS]$ ]]; then
apt update 
apt upgrade
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# INSTALO HERRAMIENTAS BÁSICAS
# ----------------------------------------------------------------
echo -e "${YELLOW}Instalar herramientas básicas: ${NC}"
read -p "¿Quieres instalar herramientas básicas? (s/n): " respuestabasicas

if [[ "$respuestabasicas" =~ ^[sS]$ ]]; then
    apt install -y snmp snmpd gzip tree ca-certificates tar lm-sensors sudo btop \
    lsof iftop man-db mailutils dnsutils rsyslog smartmontools tmux 
    echo "Paquetes básicos instalados..."
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# INSTALO HERRAMIENTAS HACKING
# ----------------------------------------------------------------
echo -e "${YELLOW}Instalar herramientas de hacking y básicos de Linux:${NC}"
read -r -p "¿Quieres instalar herramientas de pentesting? (s/n): " respuestainstalaciones

if [[ "$respuestainstalaciones" =~ ^[sS]$ ]]; then

    # Comprobar permisos de administrador
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}Ejecuta este script como root.${NC}"
        exit 1
    fi

    # Actualizar repositorios
    echo -e "${YELLOW}Actualizando repositorios...${NC}"

    if ! apt update; then
        echo -e "${RED}Error actualizando repositorios.${NC}"
        exit 1
    fi

    paquetes=(
        # Red y reconocimiento
        nmap masscan arp-scan fping traceroute mtr-tiny
        iproute2 net-tools tcpdump tshark netcat-openbsd
        socat whois curl wget dnsutils ngrep nbtscan snmp
        # Windows, SMB, LDAP y Active Directory
        smbclient ldap-utils krb5-user samba-common-bin
        # Fuerza bruta y contraseñas
        john hashcat hydra
        # WiFi y Bluetooth
        aircrack-ng iw wireless-tools bluez wavemon
        # Web y TLS
        mitmproxy ffuf gobuster whatweb nikto sqlmap
        sslscan wafw00f httpie
        # Criptografía
        openssl gnupg age
        # Linux y auditoría
        lynis lsof strace auditd chkrootkit rkhunter
        inotify-tools
        # Forense y análisis de malware
        sleuthkit yara clamav binwalk libimage-exiftool-perl
        foremost zeek suricata
        # Ingeniería inversa
        gdb radare2 checksec
        # Bases de datos y utilidades
        sqlite3 postgresql-client mariadb-client redis-tools
        jq yq ripgrep fd-find fzf tmux shellcheck git
        # Python y automatización
        python3 python3-venv python3-pip pipx
    )

    # Comprobar disponibilidad de paquetes
    echo -e "${YELLOW}Comprobando disponibilidad de paquetes...${NC}"

    paquetes_disponibles=()
    paquetes_no_disponibles=()

    for paquete in "${paquetes[@]}"; do
        candidato=$(apt-cache policy "$paquete" |
            awk '/Candidate:/ {print $2; exit}')

        if [[ -n "$candidato" && "$candidato" != "(none)" ]]; then
            paquetes_disponibles+=("$paquete")
        else
            paquetes_no_disponibles+=("$paquete")
        fi
    done

    echo ""
    echo -e "${GREEN}Paquetes disponibles: ${#paquetes_disponibles[@]}${NC}"
    echo -e "${RED}Paquetes no disponibles: ${#paquetes_no_disponibles[@]}${NC}"

    if [[ ${#paquetes_no_disponibles[@]} -gt 0 ]]; then
        echo ""
        echo -e "${YELLOW}Paquetes omitidos:${NC}"

        printf ' - %s\n' "${paquetes_no_disponibles[@]}"
    fi

    # Instalación
    if [[ ${#paquetes_disponibles[@]} -gt 0 ]]; then
        echo ""
        echo -e "${YELLOW}Instalando ${#paquetes_disponibles[@]} herramientas...${NC}"

        if apt install -y "${paquetes_disponibles[@]}"; then
            echo ""
            echo -e "${GREEN}Herramientas instaladas correctamente.${NC}"
        else
            echo ""
            echo -e "${RED}Se han producido errores durante la instalación.${NC}"
        fi
    else
        echo -e "${RED}No hay paquetes disponibles para instalar.${NC}"
    fi
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# SSH
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuración ssh: ${NC}"
read -p "¿Quieres configurar ssh? (s/n): " respuestassh

if [[ "$respuestassh" =~ ^[sS]$ ]]; then
# Evita suspensión del equipo
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
# Configuración SSH
sed -i '/#PermitRootLogin/a PermitRootLogin yes' /etc/ssh/sshd_config
sed -i '/#AddressFamily any/a AddressFamily inet' /etc/ssh/sshd_config
sed -i '/#ListenAddress 0.0.0.0/a ListenAddress 0.0.0.0' /etc/ssh/sshd_config
systemctl restart sshd &>/dev/null
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# MOTD	
# ----------------------------------------------------------------
echo -e "${YELLOW}Configurar MOTD: ${NC}"
read -p "¿Quieres configurar motd? (s/n): " respuestamotd

if [[ "$respuestamotd" =~ ^[sS]$ ]]; then
lsb_release -sd >> /etc/motd
uname -srm >> /etc/motd
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# IDIOMA
# ----------------------------------------------------------------	
echo -e "${YELLOW}Instalar idioma: ${NC}"
read -p "¿Quieres instalar idioma? (s/n): " respuestaidioma

if [[ "$respuestaidioma" =~ ^[sS]$ ]]; then

localectl set-locale LANG=en_US.UTF-8
localectl
timedatectl set-timezone Europe/Madrid
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# HORA
# ----------------------------------------------------------------
echo -e "${YELLOW}Instalar horario: ${NC}"
read -p "¿Quieres configurar hora? (s/n): " respuestahora

if [[ "$respuestahora" =~ ^[sS]$ ]]; then
apt install -y systemd-timesyncd &>/dev/null
systemctl enable systemd-timesyncd &>/dev/null
systemctl start systemd-timesyncd &>/dev/null
timedatectl set-timezone Europe/Madrid
timedatectl set-ntp true
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# SAR
# ----------------------------------------------------------------
echo -e "${YELLOW}Instalar SAR: ${NC}"
read -p "¿Quieres configurar sar? (s/n): " respuestasar

if [[ "$respuestasar" =~ ^[sS]$ ]]; then
sed -i 's/ENABLED="false"/ENABLED="true"/g' /etc/default/sysstat
systemctl enable sysstat &>/dev/null
systemctl start sysstat	&>/dev/null
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# Configuramos VIMRC
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuración vimrc: ${NC}"
read -p "¿Quieres configurar el vimrc? (s/n): " respuestavimrc

if [[ "$respuestavimrc" =~ ^[sS]$ ]]; then
cat <<EOF > $HOME/.vimrc
" Isaac 2025 - 2026.05.14
set number                                    " Muestra números de línea
set cursorline                                " Resalta línea actual
set scrolloff=5                               " Mantiene 5 líneas arriba/abajo
set incsearch                                 " Búsqueda incremental
set hlsearch                                  " Resalta resultados búsqueda
set ignorecase                                " Ignora mayúsculas/minúsculas
set smartcase                                 " Caso sensible si hay mayúsculas
set expandtab                                 " Usa espacios en lugar de tabs
set tabstop=4                                 " Número de espacios que representa un tabulador
set shiftwidth=4                              " Número de espacios para indentación automática
set wildmenu                                  " Mejor autocompletado en la línea de comandos
syntax on                                     " Activa el resaltado de sintaxis
set background=dark                           " Tema oscuro para el fondo

" Colores personalizados básicos para consola
highlight Normal ctermfg=248 ctermbg=236      " Texto gris medio / fondo gris carbón
highlight LineNr ctermfg=240                  " Números gris oscuro
highlight CursorLine ctermbg=238              " Fondo línea cursor gris plomo
highlight Keyword ctermfg=61                  " Palabras clave azul cobalto apagado
highlight Function ctermfg=94                 " Funciones púrpura oscuro
highlight Statement ctermfg=124               " Sentencias rojo sangre oscuro
highlight Visual ctermbg=240                  " Selección gris oscuro
highlight Comment ctermfg=3                   " Comentarios en amarillo

set laststatus=2                              " Siempre mostrar línea de estado
set noerrorbells                              " Sin sonidos de error
set clipboard=unnamedplus                     " Usa portapapeles del sistema
EOF
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# .BASHRC
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuración .bashrc: ${NC}"
read -p "¿Quieres configurar archivo .bashrc? (s/n): " respuestabashrc

if [[ "$respuestabashrc" =~ ^[sS]$ ]]; then
cat <<EOF > ~/.bashrc
# ~/.bashrc: executed by bash(1) for non-login shells.

# Note: PS1 is set in /etc/profile, and the default umask is defined
# in /etc/login.defs. You should not need this unless you want different
# defaults for root.
# PS1='${debian_chroot:+($debian_chroot)}\h:\w\$ '
# umask 022

# Titulo de ventana para putty
PROMPT_COMMAND='echo -ne "\033]0;${USER}@${HOSTNAME}: ${PWD}\007"'

# Fancy bash prompt
PS1='\[\e[0;90m\]\u\[\e[1;35m\][\H]\[\e[0m\] \[\e[1;37;41m\] \w \[\e[0m\]$: '

# Custom ls colors
export LS_COLORS="di=90:fi=37:ln=1;33:so=1;37:pi=1;33:bd=90:cd=90:or=1;31:mi=1;31:ex=1;35"
#     di — directorios en gris oscuro técnico (bold black)
#     fi — archivos normales en gris medio
#     ln — enlaces simbólicos en amarillo (bold yellow)
#     so — sockets en blanco brillante (bold white)
#     pi — pipes (tuberías) en amarillo (bold yellow)
#     bd — dispositivos de bloque en gris carbón (bold black)
#     cd — dispositivos de carácter en gris plomo (bold black)
#     or — archivos rotos en rojo brillante (bold red)
#     mi — archivos inexistentes en rojo brillante (bold red)
#     ex — ejecutables en morado brillante (bold magenta)

# Custom aliases
alias clean='clear && source /etc/profile.d/motd-ascii.sh'
alias cp='cp -i'
alias df='df --exclude-type=tmpfs'
alias grep='grep --color=auto'
alias la='ls -lah --color=auto --group-directories-first'
alias ls='ls --color=auto --group-directories-first'
alias mv='mv -i'
alias rm='rm -i'
alias lsblk='lsblk -e7 -o NAME,MAJ:MIN,RM,SIZE,RO,TYPE,MOUNTPOINT,FSTYPE,MODEL,MODE,STATE,VENDOR,UUID'
alias find='find ./ -name'

# alias de pentesting
alias _kaonashi_descrypt='john --wordlist=/pentesting/diccionarios/kaonashi.txt --format=descrypt /pentesting/hash.txt'
alias _kaonashi_md5='john --wordlist=/pentesting/diccionarios/kaonashi.txt --format=md5crypt /pentesting/hash.txt'
alias _kaonashi_crypt_rules='john --session=yescrypt_run --wordlist=/pentesting/diccionarios/kaonashi.txt --rules --format=crypt /pentesting/hash.txt'
alias _kaonashi_sha1='john --wordlist=/pentesting/diccionarios/kaonashi.txt --format=raw-sha1 /pentesting/hash.txt'
alias _kaonashi_sha256='john --wordlist=/pentesting/diccionarios/kaonashi.txt --format=raw-sha256 /pentesting/hash.txt'
alias _kaonashi_sha512='john --wordlist=/pentesting/diccionarios/kaonashi.txt --format=sha512crypt /pentesting/hash.txt'
alias _tshark='tshark -i eth0 -f "not host 192.168.1.202"'

export VISUAL=vim
export EDITOR=vim
EOF
source ~/.bashrc
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# LOGS
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuración logs: ${NC}"
read -p "¿Quieres configurar el sistema de logs? (s/n): " respuestalogs

if [[ "$respuestalogs" =~ ^[sS]$ ]]; then
cat <<EOF > /etc/logrotate.conf
# logrotate.conf
# Isaac 2025 - 2026.05.14
weekly
rotate 52          # 52 semanas = 1 año
dateext
compress
notifempty
maxage 730         # elimina logs > 730 días (2 años)
create 640 root adm
include /etc/logrotate.d
EOF
# reinicio servicio de logs
systemctl enable rsyslog
systemctl restart rsyslog
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# AGREGO CALAVERA
# ----------------------------------------------------------------
echo -e "${YELLOW}Agrego ascii al iniciar sesion: ${NC}"
read -p "¿Quieres agregar ascii al iniciar sesion? (s/n): " respuestascii

if [[ "$respuestascii" =~ ^[sS]$ ]]; then
cat <<'EOF' > /etc/profile.d/motd-ascii.sh
#!/bin/bash
# Mostrar ASCII solo en terminal interactiva
case $- in
    *i*) ;;
    *) return ;;
esac

# información inicio de sesión
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMWWXKOkxddooooooddxkO0KNWWM:MMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMWN0dl:;;;;;;;;;;;;;;;;;;;;;;;;;;::clxOXWWMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMWXko::;;;;;;;;;;;;;;;;;;;;;;;;;;;;;:;;::cdOXWMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMWNOl:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::lkKWMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMWKd:;:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::lkXWMMMMMMMMMMMMMM"
echo "MMMMMMMMMW0o:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::lONMMMMMMMMMMMMM"
echo "MMMMMMMMWKo:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::cxXWMMMMMMMMMMM"
echo "MMMMMMMMXd:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::dXWMMMMMMMMMM"
echo "MMMMMMMWOc:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::xNMMMMMMMMMM"
echo "MMMMMMMNd:;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;::l0WMMMMMMMM"
echo "MMMMMMWKo;;;;;;;;;;;;;;;;;;:;;:clickonce;::;;;;;;;suprememage+x8;:cdKNMMMMMM"
echo "MMMMMMWKo;;;;;;;;;;;;;;;;;;;;;;;;xXxhack;:;;;;;php-framework.com;:cxXMMMMMMM"
echo -e "MMMMMMMXo:;;;;;;;;;;;;;;;;;;;;;;;:loolx1:;;;;;;;;;;;\e[1;35m_liatris_.sh\e[0m;::xNMMMMMMM"
echo "MMMMMMMNx:;;;;;;;;;;;;;;;;;;;;;;;:00000d:;;;;;;;;;;;;;;;;:0oNNee;::oKMMMMMMM"
echo "MMMMMMMW0l:;;;;;;;;;;;;;;;;;;;;;;:00000O:;;;;;;;;;;;;;;;;:00000l;::oKWMMMMMM"
echo "MMMMMMMMNkc;;;;;;;;;;;;;;;;;;;;;;:00000x:;;;;;;;;;;;;;;;;:0000dl;::dXMMMMMMM"
echo "MMMMMMMMMNkc;;;;;;;;;;;;;;;;;;;;;:000000:;;;;;;;;;;;;;;;;:00000e;::kNMMMMMMM"
echo "MMMMMMMMMMNkc::;;;;;;;;;;;;;;;;;;:000000:;;;;;;;;;;;;;;;;:00000v;::OWMMMMMMM"
echo "MMMMMMMMMMMW0dc:;;;;;cl:;;;;;;;;;:000000:;;;;;;;;;;;;;;;;:00000e;::0WMMMMMMM"
echo "MMMMMMMMMMMMMN0o:;;;;col;;;;;;;;;:000000:;;;;;;;;;;:cl;;;:00000n;::0WMMMMMMM"
echo "MMMMMMMMMMMMMMWNOoc:;:lxo:;;:;;;;:000000:;;;;;;;;::lOkc;;:00000c;:lKWMMMMMMM"
echo "MMMMMMMMMMMMMMMMWN0occ:dOxl:ll;;;:000000:;;;;;;;;::dXKo:;:00000c::dXMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMNkodlcxXX00d:;::000000:;;;;;;;::dKWNkc;::::::cdKWMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMWNOoc::oXWWNk:;;;;;;;;;;;;;;;;::dKNXN0l;::xxkx0NWMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMNkc::xNMMWKd::::::::::::::::::xKOkKOl:::xWWMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMNx::l0WMMMWN0xddddk0NWMWNxlc::::cc:cl:::KMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMW0l::cONMMMMMMMWWWWWMMMMMWKo:;:c:;:::;cl:KKMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMWOcc::0WMMMMMMMMMMMMMMMMMWkc;;coc;:ll::odoONMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMWKoc::xXWMMMMMMMMMMMMMMMMW0dlokdc:oxod0XNWMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMWddlook0KNWWMMMMMMMMMMMMWNXNWX0KNNNWWMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMWKOdollookKKO0KXWWWWNX0dkXWMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMWNKOdlll:::cdxdkOdodloKWMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMWWKxc:::cc:clccdkKWMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMNkc;;;;;:::dKWMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMN0dooodoldKWMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMWWWWWNXWMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
echo "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"
# ================= INFO DEL SISTEMA =================
echo "Información del sistema:"

# Obtener información de la CPU
CPU_INFO=$(grep -m1 'model name' /proc/cpuinfo | cut -d ':' -f2 | sed 's/^ //')
# Obtener RAM libre
RAM_LIBRE=$(free -h | awk '/^Mem:/ {print $7}')
# Obtener espacio libre en la raíz
DISK_LIBRE=$(df -h / | awk '$NF=="/" {print $4}')
# Obtener uso de disco
DISK_USED=$(df -h / | awk '$NF=="/" {print $3}')
# Obtener total de disco
DISK_TOTAL=$(df -h / | awk '$NF=="/" {print $2}')
# Obtener uptime
UPTIME_FMT=$(awk '{
  printf "%d days, %d hours, %d minutes",
  int($1/86400),
  int(($1%86400)/3600),
  int(($1%3600)/60)
}' /proc/uptime)

echo -e "\e[1;35mCPU: \e[0m$CPU_INFO"
echo -e "\e[1;35mRAM libre: \e[0m$RAM_LIBRE"
echo -e "\e[1;35mEspacio libre en /: \e[0m$DISK_LIBRE"
echo -e "\e[1;35mEspacio usado en /: \e[0m$DISK_USED"
echo -e "\e[1;35mEspacio total en /: \e[0m$DISK_TOTAL"
echo -e "\e[1;35mTiempo desde el último arranque: \e[0m$UPTIME_FMT"

uname -srm
EOF
else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# MODIFICAR EL HOSTNAME
# ----------------------------------------------------------------
echo -e "${YELLOW}Cambiar hostname: ${NC}"
read -p "¿Deseas agregar un nuevo hostname? (s/n): " respuestaHost

if [[ "$respuestaHost" =~ ^[sS]$ ]]; then
    read -p "Introduce el nuevo hostname (optim5shack.youtube): " new_hostname

    # Actualizar /etc/hostname
    echo "$new_hostname" | sudo tee /etc/hostname > /dev/null

    # Actualizar /etc/hosts
    sudo tee /etc/hosts > /dev/null <<EOF
127.0.0.1   localhost
127.0.1.1   $new_hostname

# The following lines are desirable for IPv6 capable hosts
::1     localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF

    # Actualizar hostname en tiempo real y en systemd
    sudo hostnamectl set-hostname "$new_hostname"

    echo "El hostname se ha cambiado a: $new_hostname"
else
    echo "Continuando con la instalación sin cambiar el hostname."
fi

# ----------------------------------------------------------------
# DESHABILITAR IPV6
# ----------------------------------------------------------------
echo -e "${YELLOW}Deshabilitar ipv6: ${NC}"
read -p "¿Deseas deshabilitar ipv6? (s/n): " respuestaipv6

if [[ "$respuestaipv6" =~ ^[sS]$ ]]; then
    # Reinicio red
    systemctl restart networking

    # Deshabilito IPv6
    echo -e "# Deshabilitamos IPv6\nnet.ipv6.conf.all.disable_ipv6 = 1\nnet.ipv6.conf.default.disable_ipv6 = 1\nnet.ipv6.conf.lo.disable_ipv6 = 1" >> /etc/sysctl.conf
sysctl -p
      
    # Compruebo que no devuelve IPV6
    ip -6 addr show

else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# ARCHIVO SWAP
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuración de archivo swap: ${NC}"
read -p "¿Deseas crear un archivo swap? (s/n): " respuestaswap

if [[ "$respuestaswap" =~ ^[sS]$ ]]; then
    read -p "Introduce en GB el total de memoria (ej: 2G, 4G, 8G): " new_swap
    # crear archivo swap de XGB
    sudo fallocate -l "$new_swap" /swapfile
    
    # dar permisos correctos
    sudo chmod 600 /swapfile
    
    # formatear como swap
    mkswap /swapfile
    
    # activar swap
    sudo swapon /swapfile
    
    # verificar que está activo
    swapon --show
    free -h
    
    # para que el swapfile se active en cada arranque, añade esta línea a /etc/fstab
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

    echo "Configuración completada con archivo swap: /swapfile - "$respuestaswap"B."

else
    echo "Continuando con la instalación..."
fi

# ----------------------------------------------------------------
# CONFIGURACION DE RED (ETHERNET / WIFI)
# ----------------------------------------------------------------
echo -e "${YELLOW}Configuracion de red: ${NC}"
read -p "¿Deseas configurar una interfaz de red? (s/n): " respuestared

if [[ "$respuestared" =~ ^[sS]$ ]]; then
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecuta el script como root."
        exit 1
    fi

    # Validar IPv4 (cuatro octetos entre 0 y 255)
    validar_ipv4() {
        local ip="$1"
        local octeto
        local -a partes

        [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1

        IFS='.' read -r -a partes <<< "$ip"

        for octeto in "${partes[@]}"; do
            (( 10#$octeto <= 255 )) || return 1
        done

        return 0
    }

    # Validar IP con prefijo CIDR
    validar_ip() {
        local ip="$1"
        local direccion
        local prefijo

        [[ "$ip" == */* ]] || return 1

        direccion="${ip%/*}"
        prefijo="${ip#*/}"

        validar_ipv4 "$direccion" || return 1
        [[ "$prefijo" =~ ^[0-9]{1,2}$ ]] || return 1
        (( 10#$prefijo <= 32 )) || return 1

        return 0
    }

    # Convertir prefijo CIDR a mascara de subred (ej. 255.255.255.0)
    prefijo_a_mascara() {
        local prefijo="$1"
        local mascara=""
        local bits=$prefijo
        local octeto

        for ((i=0; i<4; i++)); do
            if (( bits >= 8 )); then
                octeto=255
                ((bits-=8))
            elif (( bits > 0 )); then
                octeto=$((256 - 2**(8-bits)))
                bits=0
            else
                octeto=0
            fi
            mascara+="${mascara:+.}$octeto"
        done

        echo "$mascara"
    }

    # Dectección de interfaces
    echo
    echo "Interfaces detectadas:"
    ip -br link
    # opción de confgiuración de red
    echo
    echo "Tipo de conexion:"
    echo "1) Ethernet"
    echo "2) WiFi"

    read -p "Opcion: " tipo_red

    case "$tipo_red" in
        1)
            tipo="ethernet"
            ;;
        2)
            tipo="wifi"
            ;;
        *)
            echo "Opcion incorrecta."
            exit 1
            ;;
    esac

    # Mostrar interfaces disponibles
    echo
    if [[ "$tipo" == "wifi" ]]; then
        echo "Interfaces WiFi:"

        for i in /sys/class/net/*; do
            [[ -d "$i/wireless" ]] && basename "$i"
        done
    else
        echo "Interfaces Ethernet:"

        for i in /sys/class/net/*; do
            interfaz_tmp=$(basename "$i")
            [[ "$interfaz_tmp" == "lo" ]] && continue
            [[ -d "$i/wireless" ]] && continue

            echo "$interfaz_tmp"
        done
    fi

    # Seleccionar interface
    read -p "Introduce el nombre de la interfaz: " interfaz

    if [[ ! "$interfaz" =~ ^[a-zA-Z0-9_.:-]+$ ]] ||
       [[ ! -e "/sys/class/net/$interfaz" ]] ||
       [[ "$interfaz" == "lo" ]]; then

        echo "Interfaz incorrecta."
        exit 1
    fi

    if [[ "$tipo" == "wifi" && ! -d "/sys/class/net/$interfaz/wireless" ]]; then
        echo "La interfaz seleccionada no es WiFi."
        exit 1
    fi

    if [[ "$tipo" == "ethernet" && -d "/sys/class/net/$interfaz/wireless" ]]; then
        echo "La interfaz seleccionada es WiFi."
        exit 1
    fi

    # Configuración Wifi
    if [[ "$tipo" == "wifi" ]]; then
        if ! command -v wpa_passphrase &>/dev/null; then
            echo "Instalando wpasupplicant..."
            apt install -y wpasupplicant
        fi

        read -p "Introduce el SSID: " ssid
        read -s -p "Introduce la contraseña WiFi: " password
        echo

        if [[ -z "$ssid" || ${#ssid} -gt 32 ||
              "$ssid" == *\"* || "$ssid" == *\\* ]]; then

            echo "SSID incorrecto."
            exit 1
        fi

        if [[ ${#password} -lt 8 || ${#password} -gt 63 ||
              "$password" == *\"* || "$password" == *\\* ]]; then

            echo "Contraseña WPA incorrecta."
            exit 1
        fi
    fi

    # Seleccionar tip ip
    echo
    echo "Configuracion IP:"
    echo "1) Dinamica (DHCP)"
    echo "2) Fija (Estatica)"

    read -p "Selecciona una opcion: " tipo_ip
    case "$tipo_ip" in
        1)
            metodo="dhcp"
            ;;
        2)
            metodo="static"
            echo
            echo "Configuracion IP estatica:"

            read -p "Introduce IP/prefijo (ej: 192.168.1.100/24): " nueva_ip

            if ! validar_ip "$nueva_ip"; then
                echo "IP o prefijo incorrectos."
                exit 1
            fi

            direccion="${nueva_ip%/*}"
            prefijo="${nueva_ip#*/}"
            mascara=$(prefijo_a_mascara "$prefijo")

            read -p "Introduce gateway (ej: 192.168.1.1): " gateway

            if ! validar_ipv4 "$gateway"; then
                echo "Gateway incorrecto."
                exit 1
            fi

            read -p "Introduce DNS (ej: 1.1.1.1 8.8.8.8): " dns

            if [[ -z "$dns" ]]; then
                echo "Debes introducir al menos un DNS."
                exit 1
            fi

            for servidor_dns in $dns; do
                if ! validar_ipv4 "$servidor_dns"; then
                    echo "DNS incorrecto: $servidor_dns"
                    exit 1
                fi
            done
            ;;
        *)
            echo "Opcion incorrecta."
            exit 1
            ;;
    esac

    # Preparar archivos de configuración
    mkdir -p /etc/network/interfaces.d
    fecha=$(date +%Y%m%d_%H%M%S)
    archivo="/etc/network/interfaces.d/$interfaz"

    # Copia de archivo principal
    if [[ -f /etc/network/interfaces ]]; then
        cp -a /etc/network/interfaces "/etc/network/interfaces.backup_$fecha"
    fi

    # Archivo principal delega la configuración
    cat > /etc/network/interfaces <<EOF
# Configuracion general de red
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback
EOF

    # Copia de seguridad
    if [[ -f "$archivo" ]]; then
        cp -a "$archivo" "$archivo.backup_$fecha"
        echo "Copia de seguridad creada."
    fi

    # Generar configuración
    temporal=$(mktemp)

    cat > "$temporal" <<EOF
# Interfaz $interfaz

allow-hotplug $interfaz

iface $interfaz inet $metodo
EOF

    # Configuración Wifi
    if [[ "$tipo" == "wifi" ]]; then
        cat >> "$temporal" <<EOF
    wpa-ssid "$ssid"
    wpa-psk "$password"
EOF
    fi

    # Configuración Wifi estática
    if [[ "$metodo" == "static" ]]; then

        cat >> "$temporal" <<EOF
    address $direccion
    netmask $mascara
    gateway $gateway
    dns-nameservers $dns
EOF
    fi

    # Guardar configuración
    if [[ "$tipo" == "wifi" ]]; then
        install -m 600 "$temporal" "$archivo"
    else
        install -m 644 "$temporal" "$archivo"
    fi

    rm -f "$temporal"

    echo
    echo "Configuracion guardada correctamente."
    echo "Archivo: $archivo"

    # Mostrar configuración
    echo
    echo "Configuracion generada:"
    cat "$archivo"

    # Aplicar configuración
    echo

    if [[ -n "${SSH_CONNECTION:-}" ]]; then
        echo "ATENCION: Estas conectado por SSH."
        echo "No se reiniciara la interfaz automaticamente."
        echo "Los cambios se aplicaran durante una ventana de mantenimiento."
    else

        read -p "¿Deseas aplicar ahora la configuracion? (s/n): " aplicar

        if [[ "$aplicar" =~ ^[sS]$ ]]; then
            echo "Aplicando configuracion..."
            ifdown "$interfaz" 2>/dev/null || true
            ifup "$interfaz"

            echo
            echo "Estado de las interfaces:"
            ip -br addr

            echo
            echo "Tabla de rutas:"
            ip route
        else
            echo "Configuracion guardada sin aplicar."
        fi
    fi

else
    echo "Continuando con la instalacion..."
fi

# ----------------------------------------------------------------
# REINICIAR SERVIDOR
# ----------------------------------------------------------------
echo -e "${YELLOW}Reiniciar servidor: ${NC}"
read -p "¿Deseas reiniciar servidor? (s/n): " respuestaReiniciar
    # Reinicio
    reboot
else
    echo "Hack the world."
fi
# ----------------------------------------------------------------



