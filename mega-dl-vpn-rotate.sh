#!/bin/bash
FILE_PATH="https://mega.nz/folder/6pBlVKrA#eWkjit690T9-ISA8C1lryQ"
DOWNLOAD_DIR="$PWD"

COUNTRIES=($(nordvpn countries))
COUNTRY_INDEX=47
nordvpn connect "${COUNTRIES[$COUNTRY_INDEX]}"

sleep 10

echo "Starting download..."
mega-get --ignore-quota-warn "$FILE_PATH" "$DOWNLOAD_DIR" &

sleep 10
gnome-terminal -- bash -c "./progress-bar.sh; exec bash"

while true; do
    # Wait a bit for transfer to start
    sleep 10

    while true; do
        STATUS=$(mega-transfers --limit=10 2>&1)
        echo "$STATUS"
        if ! echo "$STATUS" | grep -q "ACTIVE"; then
            echo "[WARNING] Downloads stuck - Quota reached."
            echo "[INFO] Waiting before retry..."
            sleep 5

	    STATUS=$(mega-transfers --limit=10 2>&1)
	    echo "$STATUS"	
	    if ! echo "$STATUS" | grep -q "ACTIVE"; then
		    # Stop MEGA cleanly
		    mega-quit
		    nordvpn disconnect
		    echo "[INFO] VPN jump initiated. INDEX: ${COUNTRY_INDEX}"
		    nordvpn connect "${COUNTRIES[$COUNTRY_INDEX]}"
		    COUNTRY_INDEX=$(( (COUNTRY_INDEX + 1) % ${#COUNTRIES[@]} ))

		    sleep 5
		    while true; do
			    if nordvpn status | grep -q "Status: Connected"; then
				    echo "VPN connected"
				    break
			    fi
		    done

		    # Resume transfers
		    mega-transfers -r
	    else
		    echo "[INFO] Downloads are Active. VPN jump abandoned."
	    fi	        
        fi

        # Exit loop if no active transfers
	STATUS=$(mega-transfers --limit=2 2>&1)
	if [ -z "$STATUS" ]; then
		echo "[INFO] No active transfers."
		break
	fi
        sleep 15
    done
done
