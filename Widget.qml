import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import "./modules/anilist" as Anilist
import "./modules/anilist/format.js" as Format

PluginComponent {
    id: root

    property string username: pluginData.username || ""
    property int refreshIntervalMinutes: pluginData.refreshInterval !== undefined ? pluginData.refreshInterval : 15
    property int animeLimit: pluginData.animeLimit !== undefined ? pluginData.animeLimit : 8
    property int mangaLimit: pluginData.mangaLimit !== undefined ? pluginData.mangaLimit : 8
    property int displayDays: pluginData.displayDays !== undefined ? pluginData.displayDays : 5
    property string barMode: pluginData.barMode || "next_airing"
    property string pillDisplayMode: pluginData.pillDisplayMode || "title_time"
    property string timeFormat: pluginData.timeFormat || "24h"
    property bool showMangaQueue: pluginData.showMangaQueue !== false
    property bool notifyOnAired: pluginData.notifyOnAired !== false
    property double nowSeconds: Date.now() / 1000
    property string notificationWindowMinutes: "10"
    property var notifiedEpisodes: ({})

    onPluginDataChanged: {
        var previousUsername = root.username;
        root.username = pluginData.username || "";
        root.refreshIntervalMinutes = pluginData.refreshInterval !== undefined ? pluginData.refreshInterval : 15;
        root.animeLimit = pluginData.animeLimit !== undefined ? pluginData.animeLimit : 8;
        root.mangaLimit = pluginData.mangaLimit !== undefined ? pluginData.mangaLimit : 8;
        root.displayDays = pluginData.displayDays !== undefined ? pluginData.displayDays : 5;
        root.barMode = pluginData.barMode || "next_airing";
        root.pillDisplayMode = pluginData.pillDisplayMode || "title_time";
        root.timeFormat = pluginData.timeFormat || "24h";
        root.showMangaQueue = pluginData.showMangaQueue !== false;
        root.notifyOnAired = pluginData.notifyOnAired !== false;

        if (previousUsername !== root.username) {
            root.notifiedEpisodes = ({});
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.nowSeconds = Date.now() / 1000
    }

    Anilist.AnilistService {
        id: service
        username: root.username
        refreshIntervalMs: root.refreshIntervalMinutes * 60 * 1000
        animeLimit: root.animeLimit
        mangaLimit: root.mangaLimit
        displayDays: root.displayDays
    }

    function formatAiring(ts) {
        if (!ts) {
            return "No schedule";
        }

        if (root.timeFormat === "12h") {
            return Qt.formatDateTime(new Date(ts * 1000), "ddd d MMM, hh:mm AP");
        }

        return Qt.formatDateTime(new Date(ts * 1000), "ddd d MMM, hh:mm");
    }

    function timeOnly(ts) {
        return Format.timeOnly(ts, root.timeFormat === "12h");
    }

    function notificationKey(item) {
        return String(item.id) + ":" + String(item.nextEpisode) + ":" + String(item.airingAt);
    }

    function pruneNotificationState() {
        var cutoff = Math.floor(Date.now() / 1000) - 2 * 86400;
        var nextState = ({});
        var source = root.notifiedEpisodes || ({});

        for (var key in source) {
            if (source[key] >= cutoff) {
                nextState[key] = source[key];
            }
        }

        root.notifiedEpisodes = nextState;
    }

    function sendAiringNotification(item) {
        var title = item.title + " aired";
        var body = "Episode " + item.nextEpisode + " should be out now on AniList.";
        Quickshell.execDetached(["/usr/bin/notify-send", "-a", "AniList Tracker", "-i", "movie_info", title, body]);
    }

    function checkAiredNotifications() {
        if (!root.notifyOnAired || service.loading || service.errorText || !service.allFollowedAnime) {
            return;
        }

        var now = Math.floor(Date.now() / 1000);
        var windowSeconds = parseInt(root.notificationWindowMinutes, 10) * 60;
        var source = root.notifiedEpisodes || ({});
        var changed = false;

        for (var i = 0; i < service.allFollowedAnime.length; ++i) {
            var item = service.allFollowedAnime[i];
            if (!item.airingAt) {
                continue;
            }

            var age = now - item.airingAt;
            if (age < 0 || age > windowSeconds) {
                continue;
            }

            var key = root.notificationKey(item);
            if (source[key]) {
                continue;
            }

            root.sendAiringNotification(item);
            source[key] = now;
            changed = true;
        }

        if (changed) {
            root.notifiedEpisodes = source;
        }

        root.pruneNotificationState();
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.checkAiredNotifications()
    }

    Connections {
        target: service

        function onScheduleUpdated() {
            root.checkAiredNotifications();
        }
    }

    property string pillText: {
        if (!root.username || root.username.trim().length === 0) {
            return "Set AniList user";
        }

        if (service.loading) {
            return "Syncing...";
        }

        if (service.errorText) {
            return "AniList error";
        }

        if (root.barMode === "counts") {
            return service.animeSchedule.length + " anime / " + service.mangaQueue.length + " manga";
        }

        if (root.barMode === "stats") {
            return Format.compactNumber(service.animeStats.episodesWatched) + " eps";
        }

        if (service.nextAnime) {
            if (root.pillDisplayMode === "icon_only") {
                return "";
            }

            return service.nextAnime.title + " (" + Format.relativeTimeFromNow(service.nextAnime.airingAt) + ")";
        }

        return "No upcoming anime";
    }

    property string detailsText: {
        if (!root.username || root.username.trim().length === 0) {
            return "";
        }

        if (service.errorText) {
            return service.errorText;
        }

        if (service.loading) {
            return "";
        }

        return "";
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            DankIcon {
                name: "movie_info"
                size: Theme.iconSize
                color: Theme.primary
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: root.pillText
                font.pixelSize: Theme.fontSizeMedium
                color: Theme.surfaceText
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                width: 220
                wrapMode: Text.NoWrap
                maximumLineCount: 1
                visible: text.length > 0
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            DankIcon {
                name: "movie_info"
                size: Theme.iconSize
                color: Theme.primary
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: {
                    if (root.pillDisplayMode === "icon_only")
                        return "";
                    if (service.loading)
                        return "...";
                    if (!root.username)
                        return "set";
                    if (service.nextAnime) {
                        var relative = Format.relativeTimeFromNow(service.nextAnime.airingAt);
                        return relative.length > 3 ? relative.slice(0, 3) : relative;
                    }
                    return service.mangaQueue.length.toString();
                }
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceText
                anchors.horizontalCenter: parent.horizontalCenter
                visible: text.length > 0
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: popoutRoot

            headerText: service.profile.name || "AniList Tracker"
            detailsText: root.detailsText
            showCloseButton: true
            headerActions: Component {
                Row {
                    spacing: 4

                    DankActionButton {
                        iconName: "refresh"
                        iconColor: Theme.surfaceVariantText
                        buttonSize: 28
                        tooltipText: "Refresh"
                        tooltipSide: "bottom"
                        onClicked: service.reload()
                    }

                    DankActionButton {
                        iconName: "open_in_new"
                        iconColor: Theme.surfaceVariantText
                        buttonSize: 28
                        tooltipText: "Open AniList profile"
                        tooltipSide: "bottom"
                        enabled: !!service.profile.siteUrl
                        onClicked: Qt.openUrlExternally(service.profile.siteUrl)
                    }
                }
            }

            Item {
                width: parent.width
                implicitHeight: root.popoutHeight - popoutRoot.headerHeight - popoutRoot.detailsHeight - Theme.spacingXL

                Flickable {
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: contentColumn.implicitHeight
                    clip: true

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                    }

                    Column {
                        id: contentColumn
                        width: parent.width
                        spacing: Theme.spacingM * 1.25

                        Rectangle {
                            width: parent.width
                            implicitHeight: heroContent.implicitHeight + Theme.spacingM * 2
                            radius: Theme.cornerRadius
                            color: Theme.surfaceContainer
                            border.color: Theme.outline
                            border.width: 1
                            opacity: 0.95

                            Column {
                                id: heroContent
                                anchors.fill: parent
                                anchors.margins: Theme.spacingM
                                spacing: Theme.spacingS

                                RowLayout {
                                    width: parent.width
                                    spacing: Theme.spacingM

                                    Rectangle {
                                        Layout.preferredWidth: 86
                                        Layout.preferredHeight: 118
                                        radius: Theme.cornerRadius
                                        color: Theme.surfaceContainerHigh
                                        border.color: Theme.outline
                                        border.width: 1

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            fillMode: Image.PreserveAspectCrop
                                            source: service.nextAnime ? service.nextAnime.cover : (service.profile.avatar || "")
                                            asynchronous: true
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 6

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: service.profile.name || root.username || "AniList user"
                                            font.pixelSize: Theme.fontSizeLarge + 2
                                            font.weight: Font.Bold
                                            color: Theme.surfaceText
                                            elide: Text.ElideRight
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: service.nextAnime ? ("Next up: " + service.nextAnime.title) : "Public AniList list tracker"
                                            font.pixelSize: Theme.fontSizeMedium
                                            font.weight: Font.Medium
                                            color: Theme.primary
                                            wrapMode: Text.WordWrap
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: service.nextAnime ? ("Episode " + service.nextAnime.nextEpisode + " " + Format.relativeTimeFromNow(service.nextAnime.airingAt)) : ""
                                            font.pixelSize: Theme.fontSizeSmall
                                            color: Theme.surfaceVariantText
                                            wrapMode: Text.WordWrap
                                            visible: text.length > 0
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            visible: !!service.nextAnime
                                            text: service.nextAnime ? (root.timeOnly(service.nextAnime.airingAt) + "  |  " + Format.progressLabel(service.nextAnime)) : ""
                                            font.pixelSize: Theme.fontSizeSmall
                                            color: Theme.surfaceVariantText
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }

                                StyledText {
                                    width: parent.width
                                    text: ""
                                    font.pixelSize: Theme.fontSizeSmall
                                    color: Theme.surfaceVariantText
                                    wrapMode: Text.WordWrap
                                    visible: false
                                }
                            }
                        }

                        GridLayout {
                            width: parent.width
                            columns: 2
                            columnSpacing: Theme.spacingS
                            rowSpacing: Theme.spacingS

                            Repeater {
                                model: [
                                    {
                                        "label": "Anime entries",
                                        "value": Format.compactNumber(service.animeStats.count),
                                        "tone": Theme.primary
                                    },
                                    {
                                        "label": "Watch time",
                                        "value": Format.compactMinutes(service.animeStats.minutesWatched),
                                        "tone": Theme.secondary
                                    },
                                    {
                                        "label": "Chapters read",
                                        "value": Format.compactNumber(service.mangaStats.chaptersRead),
                                        "tone": Theme.secondary
                                    },
                                    {
                                        "label": "Manga entries",
                                        "value": Format.compactNumber(service.mangaStats.count),
                                        "tone": Theme.primary
                                    }
                                ]

                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 88
                                    radius: Theme.cornerRadius
                                    color: Theme.surfaceContainerHigh
                                    border.color: Theme.outline
                                    border.width: 1

                                    Column {
                                        anchors.fill: parent
                                        anchors.margins: Theme.spacingM
                                        spacing: Theme.spacingXS

                                        StyledText {
                                            text: modelData.value
                                            font.pixelSize: Theme.fontSizeLarge + 1
                                            font.weight: Font.Bold
                                            color: modelData.tone
                                        }

                                        StyledText {
                                            width: parent.width
                                            text: modelData.label
                                            font.pixelSize: Theme.fontSizeSmall
                                            color: Theme.surfaceVariantText
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            implicitHeight: animeSectionContent.implicitHeight + Theme.spacingM * 2
                            radius: Theme.cornerRadius
                            color: Theme.surfaceContainer
                            border.color: Theme.outline
                            border.width: 1
                            opacity: 0.96

                            Column {
                                id: animeSectionContent
                                anchors.fill: parent
                                anchors.margins: Theme.spacingM
                                spacing: Theme.spacingM

                                Row {
                                    width: parent.width
                                    spacing: Theme.spacingS

                                    StyledText {
                                        text: "Upcoming anime"
                                        font.pixelSize: Theme.fontSizeMedium + 1
                                        font.weight: Font.Bold
                                        color: Theme.surfaceText
                                    }

                                    StyledText {
                                        text: service.animeSchedule.length.toString()
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: Theme.primary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                StyledText {
                                    width: parent.width
                                    text: ""
                                    font.pixelSize: Theme.fontSizeSmall
                                    color: Theme.surfaceVariantText
                                    wrapMode: Text.WordWrap
                                    visible: false
                                }

                                Column {
                                    width: parent.width
                                    spacing: Theme.spacingM

                                    Repeater {
                                        model: service.animeScheduleByDay

                                        delegate: Column {
                                            required property var modelData
                                            width: parent.width
                                            spacing: Theme.spacingS

                                            Row {
                                                spacing: Theme.spacingS

                                                StyledText {
                                                    text: modelData.label
                                                    font.pixelSize: Theme.fontSizeMedium
                                                    font.weight: Font.Bold
                                                    color: Theme.primary
                                                }

                                                StyledText {
                                                    text: modelData.items.length + " shows"
                                                    font.pixelSize: Theme.fontSizeSmall
                                                    color: Theme.surfaceVariantText
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                            }

                                            Column {
                                                width: parent.width
                                                spacing: Theme.spacingS

                                                Repeater {
                                                    model: modelData.items

                                                    delegate: Rectangle {
                                                        required property var modelData
                                                        width: parent.width
                                                        height: 138
                                                        radius: Theme.cornerRadius
                                                        color: Theme.surfaceContainerHigh
                                                        border.color: Theme.outline
                                                        border.width: 1

                                                        RowLayout {
                                                            anchors.fill: parent
                                                            anchors.margins: Theme.spacingS
                                                            spacing: Theme.spacingM

                                                            Rectangle {
                                                                Layout.preferredWidth: 92
                                                                Layout.preferredHeight: 122
                                                                radius: Theme.cornerRadius
                                                                color: Theme.surface

                                                                Image {
                                                                    anchors.fill: parent
                                                                    anchors.margins: 1
                                                                    fillMode: Image.PreserveAspectCrop
                                                                    source: modelData.cover
                                                                    asynchronous: true
                                                                }
                                                            }

                                                            ColumnLayout {
                                                                Layout.fillWidth: true
                                                                spacing: 5

                                                                StyledText {
                                                                    Layout.fillWidth: true
                                                                    text: modelData.title
                                                                    font.pixelSize: Theme.fontSizeMedium + 1
                                                                    font.weight: Font.Medium
                                                                    color: Theme.surfaceText
                                                                    elide: Text.ElideRight
                                                                }

                                                                StyledText {
                                                                    Layout.fillWidth: true
                                                                    text: ""
                                                                    font.pixelSize: Theme.fontSizeSmall
                                                                    color: Theme.surfaceVariantText
                                                                    elide: Text.ElideRight
                                                                    visible: false
                                                                }

                                                                StyledText {
                                                                    text: Format.relativeTimeFromNow(modelData.airingAt) + "  |  " + root.formatAiring(modelData.airingAt)
                                                                    font.pixelSize: Theme.fontSizeSmall
                                                                    font.weight: Font.Medium
                                                                    color: Theme.primary
                                                                    wrapMode: Text.WordWrap
                                                                }

                                                                StyledText {
                                                                    text: ""
                                                                    font.pixelSize: Theme.fontSizeSmall
                                                                    color: Theme.surfaceVariantText
                                                                    wrapMode: Text.WordWrap
                                                                    visible: false
                                                                }

                                                                StyledText {
                                                                    text: Format.progressLabel(modelData)
                                                                    font.pixelSize: Theme.fontSizeSmall
                                                                    color: Theme.surfaceVariantText
                                                                }
                                                            }

                                                            Rectangle {
                                                                Layout.preferredWidth: 56
                                                                Layout.preferredHeight: 34
                                                                radius: Theme.cornerRadius
                                                                color: openAnimeArea.containsMouse ? Theme.primaryContainer : Theme.surface
                                                                border.color: Theme.primary
                                                                border.width: 1

                                                                StyledText {
                                                                    anchors.centerIn: parent
                                                                    text: "Open"
                                                                    color: Theme.primary
                                                                }

                                                                MouseArea {
                                                                    id: openAnimeArea
                                                                    anchors.fill: parent
                                                                    hoverEnabled: true
                                                                    cursorShape: Qt.PointingHandCursor
                                                                    onClicked: Qt.openUrlExternally(modelData.siteUrl)
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    StyledText {
                                        visible: service.animeScheduleByDay.length === 0 && !service.loading
                                        width: parent.width
                                        text: "No upcoming anime airing data was found for the current AniList list states."
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: Theme.surfaceVariantText
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: root.showMangaQueue
                            width: parent.width
                            implicitHeight: mangaSectionContent.implicitHeight + Theme.spacingM * 2
                            radius: Theme.cornerRadius
                            color: Theme.surfaceContainer
                            border.color: Theme.outline
                            border.width: 1
                            opacity: 0.96

                            Column {
                                id: mangaSectionContent
                                anchors.fill: parent
                                anchors.margins: Theme.spacingM
                                spacing: Theme.spacingM

                                Row {
                                    width: parent.width
                                    spacing: Theme.spacingS

                                    StyledText {
                                        text: "Manga queue"
                                        font.pixelSize: Theme.fontSizeMedium + 1
                                        font.weight: Font.Bold
                                        color: Theme.surfaceText
                                    }

                                    StyledText {
                                        text: service.mangaQueue.length.toString()
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: Theme.secondary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                StyledText {
                                    width: parent.width
                                    text: ""
                                    font.pixelSize: Theme.fontSizeSmall
                                    color: Theme.surfaceVariantText
                                    wrapMode: Text.WordWrap
                                    visible: false
                                }

                                Column {
                                    width: parent.width
                                    spacing: Theme.spacingS

                                    Repeater {
                                        model: service.mangaQueue

                                        delegate: Rectangle {
                                            required property var modelData
                                            width: parent.width
                                            height: 132
                                            radius: Theme.cornerRadius
                                            color: Theme.surfaceContainerHigh
                                            border.color: Theme.outline
                                            border.width: 1

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.margins: Theme.spacingS
                                                spacing: Theme.spacingM

                                                Rectangle {
                                                    Layout.preferredWidth: 92
                                                    Layout.preferredHeight: 116
                                                    radius: Theme.cornerRadius
                                                    color: Theme.surface

                                                    Image {
                                                        anchors.fill: parent
                                                        anchors.margins: 1
                                                        fillMode: Image.PreserveAspectCrop
                                                        source: modelData.cover
                                                        asynchronous: true
                                                    }
                                                }

                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 4

                                                    StyledText {
                                                        Layout.fillWidth: true
                                                        text: modelData.title
                                                        font.pixelSize: Theme.fontSizeMedium + 1
                                                        font.weight: Font.Medium
                                                        color: Theme.surfaceText
                                                        elide: Text.ElideRight
                                                    }

                                                    StyledText {
                                                        Layout.fillWidth: true
                                                        text: Format.statusLabel(modelData.format) + " / " + Format.statusLabel(modelData.releaseStatus)
                                                        font.pixelSize: Theme.fontSizeSmall
                                                        color: Theme.surfaceVariantText
                                                        elide: Text.ElideRight
                                                    }

                                                    StyledText {
                                                        text: Format.progressLabel(modelData)
                                                        font.pixelSize: Theme.fontSizeSmall
                                                        font.weight: Font.Medium
                                                        color: Theme.secondary
                                                    }

                                                    StyledText {
                                                        text: "Last list activity " + Format.relativeTimeFromNow(modelData.updatedAt)
                                                        font.pixelSize: Theme.fontSizeSmall
                                                        color: Theme.surfaceVariantText
                                                    }

                                                    StyledText {
                                                        text: modelData.score ? ("Your score " + Format.scoreLabel(modelData.score)) : "No score set"
                                                        font.pixelSize: Theme.fontSizeSmall
                                                        color: Theme.surfaceVariantText
                                                    }
                                                }

                                                Rectangle {
                                                    Layout.preferredWidth: 54
                                                    Layout.preferredHeight: 32
                                                    radius: Theme.cornerRadius
                                                    color: openMangaArea.containsMouse ? Theme.primaryContainer : Theme.surface
                                                    border.color: Theme.primary
                                                    border.width: 1

                                                    StyledText {
                                                        anchors.centerIn: parent
                                                        text: "Open"
                                                        color: Theme.primary
                                                    }

                                                    MouseArea {
                                                        id: openMangaArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: Qt.openUrlExternally(modelData.siteUrl)
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    StyledText {
                                        visible: service.mangaQueue.length === 0 && !service.loading
                                        width: parent.width
                                        text: "No followed manga entries were returned for the current AniList list states."
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: Theme.surfaceVariantText
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    popoutWidth: pluginData.popoutWidth !== undefined ? pluginData.popoutWidth : 520
    popoutHeight: pluginData.popoutHeight !== undefined ? pluginData.popoutHeight : 720
}
