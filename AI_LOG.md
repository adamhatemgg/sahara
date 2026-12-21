AI Usage log -syspet (Sahara)
Tool used: Gemini
Date: 21 DEC
1- senses ('checks.sh') 
 -Buliding thr system matrics collection loop in (checks.sh)
 -what ai was used for: used to know how to get clean numeric values for 'cpu'    'mem' 'disk' 'load'
 -outcome:Implemented the 'while true' loop outputting live metrics every interval and verified the output format directly in the terminal.
 
2-face (index.html , style.css , script.js)
 -While building the frontend dashboard for Sahra | SysPet
 -what ai was used for: Structuring the HTML/CSS layout and writing the JavaScript 'fetch()' polling loop to read 'status.json' periodically and update the pet's mood, metrics, and security indicators on screen without manual refreshes.
 -outcome:Built the local dashboard and verified live updates in the browser via 'http://localhost:8000'.
 
 3- Brain (brain/brain.sh)
 
 -while designing the mood logic and preparing the submission.
 -what ai was used for: Getting ideas on how to map system metrics to different pet moods ('tired', 'hungry', 'worried', 'sleeping', 'happy') and how to read the latest incoming line ('last_line') so the script always evaluates the most recent CPU, memory, disk, and load readings
 -outcome Implemented the 'while read -r last_line' loop with 'cut' and 'if/elif' mood thresholds, verified live JSON updates and CSV history logging ('brain/history.csv')
 
 4-guard (security 'checks.sh')
 -While adding host security monitoring functions to 'checks.sh'.
 -what ai was used for: Structuring bash functions to detect failed SSH logins ('journalctl' / 'auth.log'), newly opened ports ('ss -tuln' compared against 'ports.baseline' using 'comm'), unauthorized high-CPU processes ('proc.allowlist'), file integrity changes ('sha256sum' against 'files.baseline'), and writable code files
 -outcome: Added the 5 security check functions with auto-generated baseline files and verified that their counts are passed through the pipeline into 'status.json'.
