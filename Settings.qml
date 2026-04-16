import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "anilistTracker"

    StyledText {
        width: parent.width
        text: "AniList Tracker"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Shows AniList user stats, upcoming tracked anime, and an active manga queue inside a DMS popout."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "AniList account"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StringSetting {
        settingKey: "username"
        label: "AniList username"
        description: "Public AniList username to query over GraphQL. Private lists and OAuth can be added later."
        placeholder: "your-anilist-name"
        defaultValue: ""
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Display"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    SelectionSetting {
        settingKey: "barMode"
        label: "Bar indicator"
        description: "Choose what the DMS bar pill should show."
        options: [
            {
                label: "Next airing",
                value: "next_airing"
            },
            {
                label: "Counts",
                value: "counts"
            },
            {
                label: "Watch stats",
                value: "stats"
            }
        ]
        defaultValue: "next_airing"
    }

    SelectionSetting {
        settingKey: "pillDisplayMode"
        label: "Pill display"
        description: "How the next-airing pill is shown in the bar."
        options: [
            {
                label: "Title + time",
                value: "title_time"
            },
            {
                label: "Icon only",
                value: "icon_only"
            }
        ]
        defaultValue: "title_time"
    }

    SelectionSetting {
        settingKey: "timeFormat"
        label: "Time format"
        description: "Controls the episode time display inside the popout."
        options: [
            {
                label: "24 hour",
                value: "24h"
            },
            {
                label: "12 hour",
                value: "12h"
            }
        ]
        defaultValue: "24h"
    }

    ToggleSetting {
        settingKey: "showMangaQueue"
        label: "Show manga queue"
        description: "Hide this if you only want anime schedule data."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "notifyOnAired"
        label: "Notify when episode airs"
        description: "Sends a desktop notification when a tracked anime episode airs while DMS is running."
        defaultValue: true
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Data"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    SliderSetting {
        settingKey: "refreshInterval"
        label: "Refresh interval"
        description: "How often to refetch AniList GraphQL data."
        defaultValue: 15
        minimum: 5
        maximum: 60
        unit: "min"
    }

    SliderSetting {
        settingKey: "animeLimit"
        label: "Anime items"
        description: "Maximum number of upcoming anime entries shown in the popout."
        defaultValue: 8
        minimum: 3
        maximum: 20
    }

    SliderSetting {
        settingKey: "displayDays"
        label: "Upcoming days"
        description: "How many upcoming days to organize into the anime schedule board."
        defaultValue: 5
        minimum: 2
        maximum: 7
        unit: "d"
    }

    SliderSetting {
        settingKey: "mangaLimit"
        label: "Manga items"
        description: "Maximum number of manga queue entries shown in the popout."
        defaultValue: 8
        minimum: 3
        maximum: 20
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Popout"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    SliderSetting {
        settingKey: "popoutWidth"
        label: "Popout width"
        description: "Width of the DMS popout."
        defaultValue: 520
        minimum: 420
        maximum: 720
        unit: "px"
    }

    SliderSetting {
        settingKey: "popoutHeight"
        label: "Popout height"
        description: "Height of the DMS popout."
        defaultValue: 720
        minimum: 540
        maximum: 900
        unit: "px"
    }
}
