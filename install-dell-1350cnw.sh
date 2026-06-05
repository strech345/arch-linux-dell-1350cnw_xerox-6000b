#!/bin/bash
# Dell 1350cnw printer installation for CachyOS / Arch Linux
# Uses the Xerox Phaser 6000B driver (compatible print engine)
# Prerequisite: xerox-phaser-6000-6010_1.0-1_i386.deb must be available
# Source: https://www.damirscorner.com/blog/posts/20251017-Installing32bitXeroxPrinterInLinux.html


set -e

DEB_FILE="${1:-xerox-phaser-6000-6010_1.0-1_i386.deb}"
PRINTER_IP="${2:-192.168.188.31}"
PRINTER_NAME="Dell1350cnw"
WORK_DIR="/tmp/xerox-driver"

if [ ! -f "$DEB_FILE" ]; then
    echo "Error: $DEB_FILE not found."
    echo "Usage: $0 <path-to-deb-file> [printer-ip]"
    exit 1
fi

echo "=== Dell 1350cnw Installation ==="
echo "Driver:     $DEB_FILE"
echo "Printer IP: $PRINTER_IP"
echo ""

# Install 32-bit libraries (the CUPS filters are 32-bit binaries)
echo "[1/6] Installing dependencies..."
sudo pacman -S --needed --noconfirm lib32-glibc lib32-ncurses lib32-gcc-libs lib32-libcups cups

# Start CUPS
echo "[2/6] Starting CUPS..."
sudo systemctl enable --now cups

# Extract .deb package
echo "[3/6] Extracting driver from .deb..."
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/extracted"
ar x "$DEB_FILE" --output="$WORK_DIR"
tar --no-same-owner -xzf "$WORK_DIR/data.tar.gz" -C "$WORK_DIR/extracted"

# Install driver files
echo "[4/6] Installing driver files..."
sudo cp "$WORK_DIR/extracted/usr/lib/cups/filter/xrhkaz"* /usr/lib/cups/filter/
sudo chmod 755 /usr/lib/cups/filter/xrhkaz*

sudo mkdir -p /usr/share/ppd/Xerox
sudo cp "$WORK_DIR/extracted/usr/share/ppd/Xerox/"*.ppd.gz /usr/share/ppd/Xerox/
sudo gunzip -f /usr/share/ppd/Xerox/Xerox_Phaser_6000B.ppd.gz

sudo mkdir -p /usr/share/cups/Xerox/dlut
sudo cp "$WORK_DIR/extracted/usr/share/cups/Xerox/dlut/"* /usr/share/cups/Xerox/dlut/

# Restart CUPS so filters are recognized
echo "[5/6] Restarting CUPS..."
sudo systemctl restart cups

# Add printer
echo "[6/6] Adding printer..."
sudo lpadmin -p "$PRINTER_NAME" -E \
    -v "socket://$PRINTER_IP:9100" \
    -P /usr/share/ppd/Xerox/Xerox_Phaser_6000B.ppd

# Set as default
lpoptions -d "$PRINTER_NAME"

# Clean up
rm -rf "$WORK_DIR"

echo ""
echo "=== Installation complete ==="
echo "Printer '$PRINTER_NAME' has been set up."
echo ""
echo "Print a test page with:"
echo "  lp -d $PRINTER_NAME /usr/share/cups/data/testprint"
