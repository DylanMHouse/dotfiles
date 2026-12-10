#!/bin/sh
uptime -p | awk '{d=h=m=0; for(i=1;i<NF;i++){if($(i+1)~/^day/)d=$i; if($(i+1)~/^hour/)h=$i; if($(i+1)~/^minute/)m=$i}; printf "%dd %dh %dm", d, h, m}'
