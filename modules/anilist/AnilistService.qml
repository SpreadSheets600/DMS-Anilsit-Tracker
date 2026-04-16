import QtQuick
import "format.js" as Format

Item {
    id: service

    visible: false

    property string username: ""
    property int refreshIntervalMs: 15 * 60 * 1000
    property int animeLimit: 12
    property int mangaLimit: 12
    property int displayDays: 5
    property string endpoint: "https://graphql.anilist.co"

    property bool loading: false
    property string errorText: ""
    property double lastLoadedAt: 0

    property var profile: ({
            "name": "",
            "avatar": "",
            "bannerImage": ""
        })

    property var animeStats: ({
            "count": 0,
            "episodesWatched": 0,
            "minutesWatched": 0,
            "meanScore": 0
        })

    property var mangaStats: ({
            "count": 0,
            "chaptersRead": 0,
            "volumesRead": 0,
            "meanScore": 0
        })

    property var animeSchedule: []
    property var animeScheduleByDay: []
    property var mangaQueue: []
    property var allFollowedAnime: []
    property var allFollowedManga: []
    property var nextAnime: null

    signal scheduleUpdated

    readonly property string dashboardQuery: ["query Dashboard($userName: String) {", "  User(name: $userName) {", "    id", "    name", "    siteUrl", "    avatar { medium }", "    bannerImage", "    statistics {", "      anime {", "        count", "        episodesWatched", "        minutesWatched", "        meanScore", "      }", "      manga {", "        count", "        chaptersRead", "        volumesRead", "        meanScore", "      }", "    }", "  }", "  animeFollowed: MediaListCollection(", "    userName: $userName,", "    type: ANIME,", "    status_in: [CURRENT, PLANNING, PAUSED, REPEATING],", "    sort: UPDATED_TIME_DESC", "  ) {", "    lists {", "      entries {", "        status", "        progress", "        score", "        updatedAt", "        media {", "          id", "          title { userPreferred english romaji native }", "          format", "          status(version: 2)", "          episodes", "          siteUrl", "          coverImage { large color }", "          nextAiringEpisode { episode airingAt timeUntilAiring }", "          studios(isMain: true) {", "            nodes { name }", "          }", "        }", "      }", "    }", "  }", "  mangaFollowed: MediaListCollection(", "    userName: $userName,", "    type: MANGA,", "    status_in: [CURRENT, PLANNING, PAUSED, REPEATING],", "    sort: UPDATED_TIME_DESC", "  ) {", "    lists {", "      entries {", "        status", "        progress", "        progressVolumes", "        score", "        updatedAt", "        media {", "          id", "          title { userPreferred english romaji native }", "          format", "          status(version: 2)", "          chapters", "          volumes", "          siteUrl", "          coverImage { large color }", "        }", "      }", "    }", "  }", "}"].join("\n")

    function resetData() {
        errorText = "";
        profile = {
            "name": username,
            "siteUrl": "",
            "avatar": "",
            "bannerImage": ""
        };
        animeStats = {
            "count": 0,
            "episodesWatched": 0,
            "minutesWatched": 0,
            "meanScore": 0
        };
        mangaStats = {
            "count": 0,
            "chaptersRead": 0,
            "volumesRead": 0,
            "meanScore": 0
        };
        animeSchedule = [];
        mangaQueue = [];
        allFollowedAnime = [];
        allFollowedManga = [];
    }

    function flattenEntries(collection) {
        if (!collection || !collection.lists) {
            return [];
        }

        var output = [];
        for (var i = 0; i < collection.lists.length; ++i) {
            var list = collection.lists[i];
            if (!list || !list.entries) {
                continue;
            }

            for (var j = 0; j < list.entries.length; ++j) {
                output.push(list.entries[j]);
            }
        }

        return output;
    }

    function mapAnimeEntry(entry) {
        var media = entry.media || {};
        var nextAiring = media.nextAiringEpisode || null;
        var studioNames = [];

        if (media.studios && media.studios.nodes) {
            for (var i = 0; i < media.studios.nodes.length; ++i) {
                if (media.studios.nodes[i] && media.studios.nodes[i].name) {
                    studioNames.push(media.studios.nodes[i].name);
                }
            }
        }

        return {
            "kind": "anime",
            "id": media.id || 0,
            "title": Format.titleFor(media.title),
            "format": media.format || "",
            "status": entry.status || "",
            "releaseStatus": media.status || "",
            "progress": entry.progress || 0,
            "score": entry.score || 0,
            "updatedAt": entry.updatedAt || 0,
            "cover": media.coverImage ? media.coverImage.large : "",
            "accent": Format.accentFrom(media.coverImage ? media.coverImage.color : "", "#2ec4b6"),
            "siteUrl": media.siteUrl || "",
            "studioLine": studioNames.join(", "),
            "totalEpisodes": media.episodes || 0,
            "nextEpisode": nextAiring ? nextAiring.episode : 0,
            "airingAt": nextAiring ? nextAiring.airingAt : 0,
            "timeUntilAiring": nextAiring ? nextAiring.timeUntilAiring : 0
        };
    }

    function mapMangaEntry(entry) {
        var media = entry.media || {};
        return {
            "kind": "manga",
            "id": media.id || 0,
            "title": Format.titleFor(media.title),
            "format": media.format || "",
            "status": entry.status || "",
            "releaseStatus": media.status || "",
            "progress": entry.progress || 0,
            "progressVolumes": entry.progressVolumes || 0,
            "score": entry.score || 0,
            "updatedAt": entry.updatedAt || 0,
            "cover": media.coverImage ? media.coverImage.large : "",
            "accent": Format.accentFrom(media.coverImage ? media.coverImage.color : "", "#ff9f1c"),
            "siteUrl": media.siteUrl || "",
            "totalChapters": media.chapters || 0,
            "totalVolumes": media.volumes || 0
        };
    }

    function buildModels(payload) {
        var user = payload.User || {};
        var userStats = user.statistics || {};
        var animeEntries = flattenEntries(payload.animeFollowed).map(mapAnimeEntry);
        var mangaEntries = flattenEntries(payload.mangaFollowed).map(mapMangaEntry);

        animeEntries.sort(function (a, b) {
            if (!a.airingAt && !b.airingAt) {
                return b.updatedAt - a.updatedAt;
            }

            if (!a.airingAt) {
                return 1;
            }

            if (!b.airingAt) {
                return -1;
            }

            return a.airingAt - b.airingAt;
        });

        mangaEntries.sort(function (a, b) {
            var aReleasing = a.releaseStatus === "RELEASING" ? 1 : 0;
            var bReleasing = b.releaseStatus === "RELEASING" ? 1 : 0;

            if (aReleasing !== bReleasing) {
                return bReleasing - aReleasing;
            }

            return b.updatedAt - a.updatedAt;
        });

        profile = {
            "name": user.name || username,
            "siteUrl": user.siteUrl || "",
            "avatar": user.avatar ? user.avatar.medium : "",
            "bannerImage": user.bannerImage || ""
        };

        animeStats = {
            "count": userStats.anime ? (userStats.anime.count || 0) : 0,
            "episodesWatched": userStats.anime ? (userStats.anime.episodesWatched || 0) : 0,
            "minutesWatched": userStats.anime ? (userStats.anime.minutesWatched || 0) : 0,
            "meanScore": userStats.anime ? (userStats.anime.meanScore || 0) : 0
        };

        mangaStats = {
            "count": userStats.manga ? (userStats.manga.count || 0) : 0,
            "chaptersRead": userStats.manga ? (userStats.manga.chaptersRead || 0) : 0,
            "volumesRead": userStats.manga ? (userStats.manga.volumesRead || 0) : 0,
            "meanScore": userStats.manga ? (userStats.manga.meanScore || 0) : 0
        };

        allFollowedAnime = animeEntries;
        allFollowedManga = mangaEntries;
        refreshDerivedLists();
    }

    function refreshDerivedLists() {
        var futureAnime = allFollowedAnime.filter(function (item) {
            return item.airingAt > 0;
        });
        var nowSeconds = Math.floor(Date.now() / 1000);
        var displayWindowSeconds = nowSeconds + Math.max(1, displayDays) * 86400;
        var windowedAnime = futureAnime.filter(function (item) {
            return item.airingAt <= displayWindowSeconds;
        });

        animeSchedule = (windowedAnime.length > 0 ? windowedAnime : futureAnime).slice(0, Math.max(1, animeLimit));
        mangaQueue = allFollowedManga.slice(0, Math.max(1, mangaLimit));
        nextAnime = animeSchedule.length > 0 ? animeSchedule[0] : null;

        var grouped = [];
        for (var i = 0; i < animeSchedule.length; ++i) {
            var item = animeSchedule[i];
            var bucketKey = Format.calendarBucketKey(item.airingAt);
            var existing = null;

            for (var j = 0; j < grouped.length; ++j) {
                if (grouped[j].key === bucketKey) {
                    existing = grouped[j];
                    break;
                }
            }

            if (!existing) {
                existing = {
                    "key": bucketKey,
                    "label": Format.dayBucketLabel(item.airingAt),
                    "items": []
                };
                grouped.push(existing);
            }

            existing.items.push(item);
        }

        animeScheduleByDay = grouped;
        scheduleUpdated();
    }

    function parseGraphQlErrors(errors) {
        if (!errors || !errors.length) {
            return "Unknown AniList error";
        }

        return errors.map(function (item) {
            return item.message || "Unknown AniList error";
        }).join(" | ");
    }

    function reload() {
        if (!username || !username.trim()) {
            loading = false;
            resetData();
            errorText = "Set an AniList username in shell.qml to load data.";
            return;
        }

        loading = true;
        errorText = "";

        var request = new XMLHttpRequest();
        request.open("POST", endpoint);
        request.setRequestHeader("Accept", "application/json");
        request.setRequestHeader("Content-Type", "application/json");

        request.onreadystatechange = function () {
            if (request.readyState !== XMLHttpRequest.DONE) {
                return;
            }

            loading = false;

            if (request.status < 200 || request.status >= 300) {
                errorText = "AniList request failed: HTTP " + request.status;
                return;
            }

            var payload;
            try {
                payload = JSON.parse(request.responseText);
            } catch (error) {
                errorText = "AniList response was not valid JSON.";
                return;
            }

            if (payload.errors && payload.errors.length) {
                errorText = parseGraphQlErrors(payload.errors);
                return;
            }

            if (!payload.data) {
                errorText = "AniList returned an empty response.";
                return;
            }

            buildModels(payload.data);
            lastLoadedAt = Date.now();
        };

        request.send(JSON.stringify({
            "query": dashboardQuery,
            "variables": {
                "userName": username.trim()
            }
        }));
    }

    onUsernameChanged: reload()
    onAnimeLimitChanged: refreshDerivedLists()
    onMangaLimitChanged: refreshDerivedLists()
    onDisplayDaysChanged: refreshDerivedLists()
    onRefreshIntervalMsChanged: refreshTimer.restart()

    Timer {
        id: refreshTimer
        interval: service.refreshIntervalMs
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: service.reload()
    }
}
