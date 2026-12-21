SysPet (Sahara)

SysPet (Sahara) is a lightweight Linux system health and security monitor represented as a virtual pet. It reads live performance metrics and security checks from your machine every 5 seconds and updates the pet's mood in real time through a local web dashboard.

Features
-System Monitoring (checks.sh): Polls live CPU usage, Memory usage, Disk usage, and system Load average every 5 seconds.
-Security Guard (checks.sh):Monitors failed SSH logins, newly opened ports, unauthorized high-CPU processes, file integrity changes (SHA-256), and writable project files.
-Mood Engine (brain/brain.sh):Evaluates incoming metrics to set the pet's mood ('happy', 'sleeping', 'tired', 'hungry', 'worried'), updates 'status.json', and logs history to 'brain/history.csv'.
-Live Web Interface ('index.html', 'style.css', 'script.js'):** Displays the pet's current mood, system stats, and security counters live in the browser.

Requirements
-Linux environment (VM)
-Bash and standard Linux utilities ('top', 'free', 'df', 'ss', 'awk', 'comm', 'sha256sum')
-Python 3 (for serving the local web interface)

Project Structure
-'checks.sh' — Collector and Guard script (gathers metrics every 5 seconds and runs security checks)
-'brain/brain.sh' — Brain script (evaluates moods, writes 'status.json' and 'brain/history.csv')
-'index.html', 'style.css', 'script.js' — Web dashboard files
-'DESIGN.md' — System architecture and component breakdown
-'AI_LOG.md' — Log of AI tool usage during development
-'evidence/' — Stress diary experiments, bug stories, and decision log

How to Run
Run both commands from the project root ('~/sahara'):

1-Start the Collector and Brain pipeline:
   bash
   bash checks.sh | bash brain/brain.sh
