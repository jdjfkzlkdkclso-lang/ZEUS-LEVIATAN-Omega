#!/data/data/com.termux/files/usr/bin/bash
while true; do
    clear
    echo -e "\033[0;36m╔══════════════════════════════════════════════════════════╗\033[0m"
    echo -e "\033[0;36m║          ZEUS-LEVIATÁN MONITOR PREMIUM vΩ.99 💎          ║\033[0m"
    echo -e "\033[0;36m╚══════════════════════════════════════════════════════════╝\033[0m"
    
    # Extracción segura de PID en Termux sin pgrep
    ENGINE_PID=$(ps aux | grep "[z]eus_leviatan_engine.sh" | awk '{print $2}')
    [ -n "$ENGINE_PID" ] && STATUS="\033[0;32mACTIVO ($ENGINE_PID)\033[0m" || STATUS="\033[0;31mOFFLINE\033[0m"
    
    echo -e "\n📊 ESTADO GLOBAL: $STATUS"
    echo -e "📁 ENTIDADES ASIMILADAS: $(ls -1 ${HOME}/ZEUS_LEVIATAN_Ω/modules 2>/dev/null | wc -l)"
    echo -e "💾 PESO DB MASTER: $(du -sh ${HOME}/ZEUS_LEVIATAN_Ω/database/ZEUS_LEVIATAN_MASTER.db 2>/dev/null | awk '{print $1}')"
    echo -e "⏰ ÚLTIMO PULSO: $(tail -n 1 ${HOME}/ZEUS_LEVIATAN_Ω/logs/zeus_heartbeat.log 2>/dev/null | cut -d':' -f2-)"
    echo -e "\n[Ctrl+C para salir]"
    sleep 2
done
