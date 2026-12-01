#!/usr/bin/env bash
set -ex

# Wait for the desktop to be ready
/usr/bin/desktop_ready

for f in $HOME/Desktop/*.desktop; do
    chmod +x "$f"; gio set -t string "$f" metadata::xfce-exe-checksum "$(sha256sum "$f" | awk '{print $1}')"
done

# igv_launch.sh persists IGV's settings in the user's Documents folder and
# opens the genome matching the workspace's assembly.
DEFAULT_ARGS=""

# Allow overriding the default arguments via the APP_ARGS env variable
ARGS=${APP_ARGS:-$DEFAULT_ARGS}

# Define the IGV start command
START_COMMAND="/opt/igv/igv_launch.sh"

# Launch IGV. igv_launch.sh execs igv.sh, which runs java as a child rather
# than exec'ing it, so the launcher's PID lives exactly as long as IGV does.
echo "Starting IGV Genome Browser with command: $START_COMMAND $ARGS"
eval "$START_COMMAND $ARGS" &
IGV_PID=$!

# Only do process monitoring if env variable is set
if [ -n "$MONITOR_PROCESS" ]; then
    echo "Entering process monitoring loop"
    set +x
    while true
    do
        if ! kill -0 $IGV_PID 2>/dev/null
        then
            echo "IGV application not found, terminating xfce4 session"
            /dockerstartup/session_logout.sh
            break
        fi
        sleep 1
    done
    set -x
fi
