#!/usr/bin/env bash
set -ex

# Wait for the desktop to be ready
/usr/bin/desktop_ready

for f in $HOME/Desktop/*.desktop; do
    chmod +x "$f"; gio set -t string "$f" metadata::xfce-exe-checksum "$(sha256sum "$f" | awk '{print $1}')"
done

# Persist IGV's per-user state in the user's private Documents folder. $HOME
# is recreated with each container, so without this every session started
# from defaults. IGV (2.x and 3.x alike) keeps:
#   ~/igv   prefs.properties (all settings), cached genomes, autosaved sessions
#   ~/.igv  java_arguments (JVM options, e.g. the memory limit)
# Both are symlinked into IGVUserData, which IGV 2.x and 3.x share, as they
# share ~/igv on a desktop install.
set +e
IGV_USER_DATA=$HOME/Workspace/Documents/$USERNAME/IGVUserData
mkdir -p "$IGV_USER_DATA/igv" "$IGV_USER_DATA/.igv"
if [ -d "$IGV_USER_DATA" ]; then
    ln -s "$IGV_USER_DATA/igv" $HOME/igv
    ln -s "$IGV_USER_DATA/.igv" $HOME/.igv
fi
set -e

# Open the genome matching the workspace's assembly. IGV saves whichever
# genome is loaded as its default on exit, so a GRCh 38 workspace is set
# explicitly too; otherwise a GRCh 37 session would leave later ones on hg19.
# With no assembly set, IGV opens the user's saved default.
case "$GH_WORKSPACE_ASSEMBLY" in
    GRCh_37*) DEFAULT_ARGS="-g hg19" ;;
    GRCh_38*) DEFAULT_ARGS="-g hg38" ;;
    *)        DEFAULT_ARGS="" ;;
esac

# Allow overriding the default arguments via the APP_ARGS env variable
ARGS=${APP_ARGS:-$DEFAULT_ARGS}

# Define the IGV start command
START_COMMAND="/opt/igv/igv.sh"

# Launch IGV. igv.sh runs java as a child rather than exec'ing it, so the
# launcher's PID lives exactly as long as IGV does.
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
