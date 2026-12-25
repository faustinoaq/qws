# Environment notes (this machine)

- This is WSL2 with mirrored networking. A connection to a **closed** port on `127.0.0.1` / `localhost` is silently dropped and hangs instead of being refused. Always use a timeout: `curl -m 5 ...`, `urllib.request.urlopen(url, timeout=5)`, `fetch` with an `AbortSignal.timeout(5000)`. A timeout here means "nothing is listening".
- Before using a port, check it is free with `ss -ltn | grep :PORT`. Port 8139 is the local model server: never use it, never stop it.
- To start a local server, run it detached: `nohup setsid COMMAND > server.log 2>&1 < /dev/null &`, wait 2 s and check it with `ss -ltn`. If it is not listening (a sandbox may kill background processes when the command ends), do not retry or debug it: give the user the exact command to run and move on.
- Never kill processes by name (`pkill python`, `killall node`): other projects' servers run here. Stop only a PID you started.
