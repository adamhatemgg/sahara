  1-Collector / Senses (checks.sh)
-Options: Use Python (psutil) or use Bash with built-in Linux commands (top, free, df).
-Choice: Bash with Linux commands running every 5 seconds.
-Why: It works right away on Ubuntu without installing anything extra. Checking every 5 seconds is fast enough to see live changes without slowing down the computer.

2-Brain (brain/brain.sh)
-Options: Read data from a saved file or stream it directly using a Unix pipe (bash checks.sh | bash brain/brain.sh).
-Choice: Use a Unix pipe, read last_line, convert numbers to integers, use an if/elif mood order, and save to status.json and history.csv.
-Why:
  -The pipe sends live data straight from the collector with no delay.
  -Reading last_line makes sure the brain always uses the newest numbers.
  -Turning CPU and Memory into whole numbers makes it easy to compare them in Bash.
  -Using a priority order (tired -> hungry -> worried -> sleeping -> happy) avoids confusion if two things are high at the same time.
  -Using status.json for the live page and history.csv for saving past records keeps the website fast while still keeping a full history.

3-Guard / Guard Dog (Security in checks.sh)
-Options:Write fixed lists of ports and files by hand in a separate script, or put the checks in checks.sh and create baseline files automatically (ports.baseline, files.baseline).
-Choice: Keep the checks in checks.sh and auto-create the baseline files on the first run.
-Why: Keeping them in one script lets everything go through one pipe to the brain. Creating baseline files automatically means the code works on any team member's computer without manual changes.

4-Web / Face (index.html, style.css, script.js)
-Options: Build a backend framework (like Flask or Node.js) with PNG images, or use python3 -m http.server 8000 with an SVG camel.
-Choice: Simple Python HTTP server reading status.json every 5 seconds, with an SVG camel and CSS animations.
-Why: The Python server is very simple and runs locally with one command. Using SVG instead of PNG lets JavaScript change the camel's face and animation just by changing one CSS class, and adding ?t=Date.now() stops the browser from showing old data.
