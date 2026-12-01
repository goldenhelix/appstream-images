#!/usr/bin/env bash
# Launch IGV for a Golden Helix workspace. Used by the standalone IGV images'
# custom_startup.sh and by the IGV desktop/panel launchers in
# ghdesktop-varseq-igv, so both behave the same:
#
#   * Persist IGV's per-user state in the user's private Documents folder.
#     $HOME is recreated with each container, so without this every session
#     starts from defaults. IGV (2.x and 3.x alike) keeps:
#       ~/igv   prefs.properties (all settings), cached genomes, autosaved sessions
#       ~/.igv  java_arguments (JVM options, e.g. the memory limit)
#     Both are symlinked into IGVUserData, which IGV 2.x and 3.x share, as
#     they share ~/igv on a desktop install.
#
#   * Open the genome matching the workspace's assembly. IGV saves whichever
#     genome is loaded as its default on exit, so a GRCh 38 workspace is set
#     explicitly too; otherwise a GRCh 37 session would leave later ones on
#     hg19. With no assembly set, IGV opens the user's saved default. A -g /
#     --genome passed by the caller wins.
#
# Arguments are passed through to igv.sh.

IGV_USER_DATA=$HOME/Workspace/Documents/$USERNAME/IGVUserData
if mkdir -p "$IGV_USER_DATA/igv" "$IGV_USER_DATA/.igv"; then
    [ -L $HOME/igv ] || ln -s "$IGV_USER_DATA/igv" $HOME/igv
    [ -L $HOME/.igv ] || ln -s "$IGV_USER_DATA/.igv" $HOME/.igv
fi

GENOME_ARGS=()
case " $* " in
    *" -g "*|*" --genome "*|*" --genome="*) ;;
    *)
        case "$GH_WORKSPACE_ASSEMBLY" in
            GRCh_37*) GENOME_ARGS=(-g hg19) ;;
            GRCh_38*) GENOME_ARGS=(-g hg38) ;;
        esac
        ;;
esac

exec /opt/igv/igv.sh "${GENOME_ARGS[@]}" "$@"
