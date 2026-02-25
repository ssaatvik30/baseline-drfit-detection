#!/bin/bash

BASE_DIR="$(pwd)"
GOLDEN_DIR="$BASE_DIR/golden_state"
CURRENT_DIR="$BASE_DIR/current_state"
REPORT_DIR="$BASE_DIR/reports"

mkdir -p "$GOLDEN_DIR" "$CURRENT_DIR" "$REPORT_DIR"

snapshot() {
	TARGET_DIR=$1

	mkdir -p "$TARGET_DIR"

	#CRONTAB
	crontab -l > "$TARGET_DIR/user_crontab.txt" 2>/dev/null

	#USERS & GROUPS
	cp /etc/passwd "$TARGET_DIR/passwd.txt"
	cp /etc/group "$TARGET_DIR/group.txt"

	#RUNNING SERVICES
	systemctl list-units --type=service --state=running > "$TARGET_DIR/running_services.txt"

	#OPEN PORTS
	ss -tulnp > "$TARGET_DIR/open_ports.txt"
}

compare() {
	REPORT_FILE="$REPORT_DIR/diff_report_$(date +%F_%H-%M).txt"
	touch "$REPORT_FILE"

	TOTAL_CHECKS=4
	FAILED_CHECKS=0

	echo "System Drift Report - $(date)" >> "$REPORT_FILE"
	
	for file in passwd.txt group.txt running_services.txt open_ports.txt
	do
		echo -e "\nChecking $file..." >> "$REPORT_FILE"
		diff "$GOLDEN_DIR/$file" "$CURRENT_DIR/$file" >> "$REPORT_FILE"

		if [ $? -ne 0 ];
		then
			FAILED_CHECKS=$((FAILED_CHECKS+1))
		fi
	done

	PASSED_CHECKS=$((TOTAL_CHECKS - FAILED_CHECKS))
	SCORE=$(( (PASSED_CHECKS * 100) / TOTAL_CHECKS ))

	echo -e "\nSystem Integrity Score: $SCORE%" >> "$REPORT_FILE"
	echo "Interity Score: $SCORE%"
	echo "Report saved at: $REPORT_FILE"
}

case "$1" in
	--init)
		echo "Creating Golden State Snapshot..."
		snapshot "$GOLDEN_DIR"
		echo "Golden State created."
		;;
	--check)
		echo "Capturing Current State..."
		snapshot "$CURRENT_DIR"
		compare
		;;
	*)
		echo "Usage:"
		echo " $0 --init # Create Golden State Snapshot"
		echo " $0 --check # Compare against Golden State Snapshot"
		exit 1
		;;
esac
