import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "format.js" as Format

PanelWindow {
    id: panel

    property string username: ""
    property int refreshIntervalMs: 15 * 60 * 1000
    property bool popupOpen: false

    anchors {
        top: true
        right: true
    }

    aboveWindows: true
    focusable: false

    width: 320
    height: 56
    margins {
        top: 14
        right: 18
    }

    AnilistService {
        id: service
        username: panel.username
        refreshIntervalMs: panel.refreshIntervalMs
    }

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#10161dcc"
        border.width: 1
        border.color: panel.popupOpen ? "#2ec4b6" : "#24313d"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 12
                color: "#17222b"
                border.width: 1
                border.color: "#31424f"

                Text {
                    anchors.centerIn: parent
                    color: "#dce8ef"
                    text: "AL"
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    Layout.fillWidth: true
                    color: "#f5fbff"
                    elide: Text.ElideRight
                    text: service.profile.name || (panel.username || "AniList base")
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true
                    color: "#90a8b8"
                    elide: Text.ElideRight
                    text: service.loading ? "Refreshing feed..." : service.animeSchedule.length > 0 ? ("Next: EP " + service.animeSchedule[0].nextEpisode + " " + Format.relativeTimeFromNow(service.animeSchedule[0].airingAt)) : (service.errorText || "No upcoming anime found")
                    font.pixelSize: 11
                }
            }

            Rectangle {
                Layout.preferredWidth: 76
                Layout.preferredHeight: 34
                radius: 14
                color: panel.popupOpen ? "#203741" : "#172028"
                border.width: 1
                border.color: panel.popupOpen ? "#2ec4b6" : "#2b3944"

                Text {
                    anchors.centerIn: parent
                    color: "#dce8ef"
                    text: panel.popupOpen ? "Close" : "Open"
                    font.pixelSize: 12
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.popupOpen = !panel.popupOpen
                }
            }
        }
    }

    PopupWindow {
        id: popup
        visible: panel.popupOpen
        width: 540
        height: 760
        grabFocus: true

        anchor.window: panel
        anchor.rect.x: panel.width - width
        anchor.rect.y: panel.height + 10

        onVisibleChanged: if (!visible)
            panel.popupOpen = false

        Rectangle {
            anchors.fill: parent
            radius: 24
            color: "#0b1117f0"
            border.width: 1
            border.color: "#21303a"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 23
                color: "#0f1720f2"
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 14

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 116
                    radius: 20
                    color: "#121d27"
                    border.width: 1
                    border.color: "#22313b"

                    Item {
                        anchors.fill: parent

                        Rectangle {
                            anchors.fill: parent
                            radius: 20
                            color: "#121d27"
                        }

                        Image {
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: service.profile.bannerImage || ""
                            asynchronous: true
                            visible: source !== ""
                            opacity: 0.25
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 20
                            color: "#091017aa"
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Rectangle {
                                Layout.preferredWidth: 74
                                Layout.preferredHeight: 74
                                radius: 22
                                color: "#18242c"
                                border.width: 1
                                border.color: "#2b3b46"

                                Image {
                                    id: avatarImage
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    fillMode: Image.PreserveAspectCrop
                                    source: service.profile.avatar || ""
                                    asynchronous: true
                                    smooth: true
                                    visible: source !== ""
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !avatarImage.visible
                                    color: "#dce8ef"
                                    text: "AL"
                                    font.bold: true
                                    font.pixelSize: 18
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Text {
                                    Layout.fillWidth: true
                                    color: "#f4fbff"
                                    elide: Text.ElideRight
                                    text: service.profile.name || panel.username || "AniList user"
                                    font.pixelSize: 22
                                    font.bold: true
                                }

                                Text {
                                    Layout.fillWidth: true
                                    color: "#9db0be"
                                    wrapMode: Text.WordWrap
                                    text: service.errorText ? service.errorText : service.loading ? "Syncing AniList data..." : service.animeSchedule.length > 0 ? ("Next episode airs " + Format.relativeTimeFromNow(service.animeSchedule[0].airingAt)) : "Stats loaded. No upcoming anime airing data matched the current follow list."
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                spacing: 8

                                Button {
                                    text: service.loading ? "Syncing" : "Refresh"
                                    enabled: !service.loading
                                    onClicked: service.reload()
                                }

                                Rectangle {
                                    Layout.preferredWidth: 78
                                    Layout.preferredHeight: 28
                                    radius: 14
                                    color: "#13252d"
                                    border.width: 1
                                    border.color: "#27404b"

                                    Text {
                                        anchors.centerIn: parent
                                        color: "#7fd7cf"
                                        text: service.animeSchedule.length + " up next"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }
                            }
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 4
                    columnSpacing: 10
                    rowSpacing: 10

                    Repeater {
                        model: [
                            {
                                "label": "Anime entries",
                                "value": Format.compactNumber(service.animeStats.count),
                                "tone": "#2ec4b6"
                            },
                            {
                                "label": "Watch time",
                                "value": Format.compactMinutes(service.animeStats.minutesWatched),
                                "tone": "#6ccff6"
                            },
                            {
                                "label": "Chapters read",
                                "value": Format.compactNumber(service.mangaStats.chaptersRead),
                                "tone": "#ff9f1c"
                            },
                            {
                                "label": "Mean score",
                                "value": Format.scoreLabel(Math.max(service.animeStats.meanScore, service.mangaStats.meanScore)),
                                "tone": "#ffd166"
                            }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: 18
                            color: "#121d27"
                            border.width: 1
                            border.color: "#22313b"

                            Column {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Text {
                                    color: modelData.tone
                                    text: modelData.value
                                    font.pixelSize: 19
                                    font.bold: true
                                }

                                Text {
                                    color: "#93a8b7"
                                    text: modelData.label
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Column {
                        width: popup.width - 52
                        spacing: 16

                        Rectangle {
                            width: parent.width
                            radius: 20
                            color: "#111a23"
                            border.width: 1
                            border.color: "#20303b"

                            Column {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 12

                                Row {
                                    width: parent.width
                                    spacing: 8

                                    Text {
                                        color: "#f4fbff"
                                        text: "Upcoming anime"
                                        font.pixelSize: 18
                                        font.bold: true
                                    }

                                    Rectangle {
                                        width: 58
                                        height: 24
                                        radius: 12
                                        color: "#11252a"
                                        border.width: 1
                                        border.color: "#27404b"

                                        Text {
                                            anchors.centerIn: parent
                                            color: "#7fd7cf"
                                            text: service.animeSchedule.length
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                    }
                                }

                                Text {
                                    width: parent.width
                                    color: "#8da5b4"
                                    wrapMode: Text.WordWrap
                                    text: "Shows upcoming episodes for anime currently tied to your followed list states."
                                    font.pixelSize: 12
                                }

                                Column {
                                    width: parent.width
                                    spacing: 10

                                    Repeater {
                                        model: service.animeSchedule

                                        delegate: Rectangle {
                                            required property var modelData
                                            width: parent.width
                                            height: 92
                                            radius: 18
                                            color: "#0e151d"
                                            border.width: 1
                                            border.color: "#1f2d37"

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                spacing: 12

                                                Rectangle {
                                                    Layout.preferredWidth: 58
                                                    Layout.preferredHeight: 72
                                                    radius: 14
                                                    color: "#16212a"
                                                    border.width: 1
                                                    border.color: "#293844"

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
                                                    spacing: 3

                                                    Text {
                                                        Layout.fillWidth: true
                                                        color: "#f5fbff"
                                                        elide: Text.ElideRight
                                                        text: modelData.title
                                                        font.pixelSize: 14
                                                        font.bold: true
                                                    }

                                                    Text {
                                                        Layout.fillWidth: true
                                                        color: "#8ba4b1"
                                                        elide: Text.ElideRight
                                                        text: modelData.studioLine || (Format.statusLabel(modelData.format) + " / " + Format.statusLabel(modelData.releaseStatus))
                                                        font.pixelSize: 11
                                                    }

                                                    Text {
                                                        color: "#7fd7cf"
                                                        text: "Episode " + modelData.nextEpisode + " " + Format.relativeTimeFromNow(modelData.airingAt)
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                    }

                                                    Text {
                                                        color: "#9bb1bf"
                                                        text: Format.absoluteDateTime(modelData.airingAt) + "  |  " + Format.progressLabel(modelData)
                                                        font.pixelSize: 11
                                                    }
                                                }

                                                Button {
                                                    text: "Open"
                                                    onClicked: Qt.openUrlExternally(modelData.siteUrl)
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: service.animeSchedule.length === 0 && !service.loading
                                        width: parent.width
                                        color: "#8da5b4"
                                        wrapMode: Text.WordWrap
                                        text: "No upcoming anime airing data was available for this user's current tracked titles."
                                        font.pixelSize: 12
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            radius: 20
                            color: "#111a23"
                            border.width: 1
                            border.color: "#20303b"

                            Column {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 12

                                Text {
                                    color: "#f4fbff"
                                    text: "Manga queue"
                                    font.pixelSize: 18
                                    font.bold: true
                                }

                                Text {
                                    width: parent.width
                                    color: "#8da5b4"
                                    wrapMode: Text.WordWrap
                                    text: "AniList does not expose future chapter release times like anime episode airtimes, so this base shows your active manga queue with release state and reading progress."
                                    font.pixelSize: 12
                                }

                                Column {
                                    width: parent.width
                                    spacing: 10

                                    Repeater {
                                        model: service.mangaQueue

                                        delegate: Rectangle {
                                            required property var modelData
                                            width: parent.width
                                            height: 92
                                            radius: 18
                                            color: "#0e151d"
                                            border.width: 1
                                            border.color: "#1f2d37"

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                spacing: 12

                                                Rectangle {
                                                    Layout.preferredWidth: 58
                                                    Layout.preferredHeight: 72
                                                    radius: 14
                                                    color: "#16212a"
                                                    border.width: 1
                                                    border.color: "#293844"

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
                                                    spacing: 3

                                                    Text {
                                                        Layout.fillWidth: true
                                                        color: "#f5fbff"
                                                        elide: Text.ElideRight
                                                        text: modelData.title
                                                        font.pixelSize: 14
                                                        font.bold: true
                                                    }

                                                    Text {
                                                        Layout.fillWidth: true
                                                        color: "#8ba4b1"
                                                        elide: Text.ElideRight
                                                        text: Format.statusLabel(modelData.format) + " / " + Format.statusLabel(modelData.releaseStatus)
                                                        font.pixelSize: 11
                                                    }

                                                    Text {
                                                        color: "#ffbf69"
                                                        text: Format.progressLabel(modelData)
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                    }

                                                    Text {
                                                        color: "#9bb1bf"
                                                        text: "Last list activity " + Format.relativeTimeFromNow(modelData.updatedAt)
                                                        font.pixelSize: 11
                                                    }
                                                }

                                                Button {
                                                    text: "Open"
                                                    onClicked: Qt.openUrlExternally(modelData.siteUrl)
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: service.mangaQueue.length === 0 && !service.loading
                                        width: parent.width
                                        color: "#8da5b4"
                                        wrapMode: Text.WordWrap
                                        text: "No followed manga entries were returned for the active list states."
                                        font.pixelSize: 12
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
