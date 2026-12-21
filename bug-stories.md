# Bug Stories — SysPet (Sahara)

## Bug 1: Wrong `cut` Field Numbers in `brain.sh`
- **Screenshot:**

  ![Bug 1 - wrong cut fields](bug1-cut.png)

- **What we thought:** We thought the second `cut -d'='` needed `-f1`, `-f2`, `-f3`, `-f4` to match the four metrics in the line.
- **What it really was:** Each `KEY=VALUE` pair only has two parts when split by `=` (`-f1` is the name and `-f2` is the value). Using `-f1` printed the word `CPU`, and using `-f3` and `-f4` returned empty values for `disk` and `load`.
- **The fix:** Changed the second `cut -d'='` to `-f2` on every line so all four variables extract the actual numbers.

## Bug 2: `syntax error near unexpected token 'then'` in `brain.sh`
- **Screenshot:**

  ![Bug 2 - elif syntax error](bug2-elif.png)

- **What we thought:** We thought the `then` keyword on line 17 was in the wrong place or the `||` condition was wrong.
- **What it really was:** There was no space between `elif` and `[` on line 16 (`elif[ $mem_int -gt 80 ]`), so Bash failed to read `elif` and threw a syntax error on `then`.
- **The fix:** Added a space after `elif` (`elif [ $mem_int -gt 80 ] || [ $disk -gt 80 ]`), and the script immediately worked and printed `Mood: Happy`.

## Bug 3: Browser Showing `Directory listing for /` Instead of the Dashboard
- **Screenshot:**

  ![Bug 3 - directory listing](bug3-server.png)

- **What we thought:** We thought `index.html` was broken or not loading in the browser.
- **What it really was:** `python3 -m http.server 8000` was started from inside the `brain/` folder instead of the main `sahara/` folder, so the browser only saw `brain.sh` and `history.csv`.
- **The fix:** Stopped the server, went back to the root folder (`cd ~/sahara`), and ran `python3 -m http.server 8000` again, which loaded the Sahra dashboard properly.
