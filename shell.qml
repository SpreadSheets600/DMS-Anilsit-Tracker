import QtQuick
import Quickshell
import "modules/anilist" as Anilist

ShellRoot {
    id: root

    property string anilistUsername: ""

    Anilist.AnilistPanel {
        screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
        username: root.anilistUsername
        refreshIntervalMs: 15 * 60 * 1000
    }
}
