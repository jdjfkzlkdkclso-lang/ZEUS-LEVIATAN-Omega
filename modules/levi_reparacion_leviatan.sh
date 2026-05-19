#!/data/data/com.termux/files/usr/bin/bash
set -e
echo "🔧 Reparando Leviatán..."
mkdir -p ~/.electrum
electrum daemon -d 2>/dev/null || true
sleep 10
electrum daemon stop 2>/dev/null || true
cat > ~/test_buscador_oro.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
cat > ~/test_seeds.txt << 'TEST'
test file content for verification
TEST
python3 ~/nucleus-core/buscador_oro.py ~/test_seeds.txt 2>/dev/null || echo "⚠️  Requiere argumento"
rm -f ~/test_seeds.txt
EOF
chmod +x ~/test_buscador_oro.sh
echo "✅ Reparación completada"
