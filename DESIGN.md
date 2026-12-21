1-Overview
SysPet (Sahara) is a lightweight Linux system health and security monitor represented as an animated camel mascot ("Sahra") on a local web dashboard. The system continuously reads live performance metrics and security checks from the host machine every 5 seconds and updates the camel's mood and stats in real time.

2-System Architecture & Data Flow
The project uses a modular Unix-pipeline architecture with four main components:
1-Collector and Guard (checks.sh) gather system metrics and security counts every 5 seconds and print them as a single KEY=VALUE line.
2-Brain (brain/brain.sh) reads that live stream through a Unix pipe, parses the values, decides the pet's mood, writes the latest state to status.json, and appends metrics to brain/history.csv.
3-A local Python HTTP server (`python3 -m http.server 8000') serves the project root (~/sahara).
4-The Web interface (index.html, style.css, script.js) fetches status.json` every 5 seconds and updates the dashboard and camel animation live.

3-Component Breakdown

Collector / Senses (checks.sh)
Runs in a continuous while true loop every 5 seconds ($Interval) using native Linux utilities:
-CPU usage via 'top -bn1 | awk '/Cpu\(s\)/ {print $2}'`.
-Memory percentage via 'free | awk '/Mem:/ {printf "%.2f",$3/$2*100}'`.
-Root disk usage percentage via 'df / | awk 'NR==2 {print $5}' | tr -d "%"`.
-System load average read from /proc/loadavg.

Brain (brain/brain.sh)
Reads incoming lines from checks.sh using while read -r last_line, extracts all nine fields with `cut`, and converts `cpu` and `mem` to integers (cpu_int, mem_int) to evaluate moods in priority order:
1.cpu_int > 80 -> tired
2.disk > 80 -> hungry
3.mem_int > 80 -> worried
4.cpu_int < 2 -> sleeping
5.Otherwise -> happy

It then writes cpu, memory, disk, load, mood, and the nested security object to status.json, and logs cpu,mem,disk,load to brain/history.csv.

Guard / Guard Dog (Security Functions in checks.sh)
Automatically creates baseline files on first run (ports.baseline, 'proc.allowlist', 'files.baseline') and performs five security checks every cycle:
-'check_failed_logins': Counts SSH authentication failures in the last 10 minutes via 'journalctl' (or '/var/log/auth.log').
-'check_new_ports': Compares active listening ports ('ss -tuln') against 'ports.baseline' using 'LC_ALL=C sort -u' and 'LC_ALL=C comm -13'.
-'check_unknown_high_cpu': Flags high-CPU processes not listed in 'proc.allowlist'.
-'check_changed_files': Verifies SHA-256 checksums of core files ('index.html', 'script.js', 'style.css', 'coll.sh') against 'files.baseline'.
-'check_read_code': Counts how many monitored project files currently have write permissions.

Web / Face ('index.html', 'style.css', 'script.js')
-Structure ('index.html'): Organized into a header (brand and SysPet badge), a two-column hero dashboard (desert camel scene on the left; mood panel, CPU/Memory/Disk cards, and alerts on the right), a Canvas history chart ('historyChart'), and a footer.
-SVG Camel & Animations ('style.css'):The camel mascot is drawn with scalable SVG elements and contains seven facial expression groups ('happy', 'tired', 'hungry', 'feverish', 'scared', 'worried', 'sleeping'). CSS uses dark desert-themed variables, Grid and Flexbox for responsive layouts (adapting below 900px and 560px), 'prefers-reduced-motion' for accessibility, and seven CSS keyframe animations ('camelBounce', 'camelDroop', 'camelNibble', 'camelShiver', camelStartle, camelLook, camelBreathe).
-Dynamic Behavior ('script.js'): loadStatus() runs on load and every 5 seconds via setInterval, fetching status.json?t= timestamp to avoid caching. updateStats() clamps and updates the CPU, Memory, and Disk percentages and progress bars. 'updatePet()' updates the mood label, icon, ASCII face, speech bubble, and wrapper CSS class to switch the SVG expression and animation. 'drawChart()' renders the history graph using the Canvas 2D API.

4-Current Limitations
-The Canvas history chart currently renders hardcoded sample arrays rather than reading live rows from 'brain/history.csv`.
-The chart time-range buttons (1h, 6h, 12h, 24h) currently toggle only their active visual state.
-The header online status dot and the System Alerts panel are currently static in the frontend JavaScript.

5-How to Run
Run both commands from the project root (~/sahara):
1-Start the Collector and Brain pipeline: bash checks.sh | bash brain/brain.sh`
2-Start the local web server: python3 -m http.server 8000
3-Open http://localhost:8000 in your browser.
