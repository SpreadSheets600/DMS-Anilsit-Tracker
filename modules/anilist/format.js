.pragma library

function clamp(value, minValue, maxValue) {
    return Math.max(minValue, Math.min(maxValue, value));
}

function titleFor(mediaTitle) {
    if (!mediaTitle) {
        return "Unknown title";
    }

    return mediaTitle.userPreferred
        || mediaTitle.english
        || mediaTitle.romaji
        || mediaTitle.native
        || "Unknown title";
}

function relativeTimeFromNow(unixSeconds) {
    if (!unixSeconds) {
        return "No schedule";
    }

    var nowSeconds = Date.now() / 1000;
    var diffSeconds = Math.round(unixSeconds - nowSeconds);
    var future = diffSeconds >= 0;
    var seconds = Math.abs(diffSeconds);

    if (seconds < 60) {
        return future ? "in under a minute" : "just now";
    }

    var minutes = Math.round(seconds / 60);
    if (minutes < 60) {
        return future ? "in " + minutes + "m" : minutes + "m ago";
    }

    var hours = Math.round(minutes / 60);
    if (hours < 48) {
        return future ? "in " + hours + "h" : hours + "h ago";
    }

    var days = Math.round(hours / 24);
    return future ? "in " + days + "d" : days + "d ago";
}

function absoluteDateTime(unixSeconds) {
    if (!unixSeconds) {
        return "Unknown time";
    }

    return Qt.formatDateTime(new Date(unixSeconds * 1000), "ddd d MMM, hh:mm");
}

function timeOnly(unixSeconds, use12Hour) {
    if (!unixSeconds) {
        return "Unknown time";
    }

    return Qt.formatDateTime(
        new Date(unixSeconds * 1000),
        use12Hour ? "hh:mm AP" : "hh:mm"
    );
}

function calendarBucketKey(unixSeconds) {
    if (!unixSeconds) {
        return "";
    }

    return Qt.formatDateTime(new Date(unixSeconds * 1000), "yyyy-MM-dd");
}

function dayBucketLabel(unixSeconds) {
    if (!unixSeconds) {
        return "Unknown day";
    }

    var target = new Date(unixSeconds * 1000);
    var now = new Date();
    var today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    var bucket = new Date(target.getFullYear(), target.getMonth(), target.getDate());
    var diffDays = Math.round((bucket.getTime() - today.getTime()) / 86400000);

    if (diffDays === 0) {
        return "Today";
    }

    if (diffDays === 1) {
        return "Tomorrow";
    }

    if (diffDays === 2) {
        return "In 2 days";
    }

    return Qt.formatDateTime(target, "dddd, d MMM");
}

function compactMinutes(minutes) {
    if (!minutes) {
        return "0h";
    }

    var hours = Math.floor(minutes / 60);
    var days = Math.floor(hours / 24);
    var remainingHours = hours % 24;

    if (days > 0) {
        return days + "d " + remainingHours + "h";
    }

    return hours + "h";
}

function compactNumber(value) {
    if (!value) {
        return "0";
    }

    if (value >= 1000000) {
        return (Math.round((value / 1000000) * 10) / 10) + "m";
    }

    if (value >= 1000) {
        return (Math.round((value / 1000) * 10) / 10) + "k";
    }

    return String(value);
}

function statusLabel(status) {
    if (!status) {
        return "UNKNOWN";
    }

    return String(status).replace(/_/g, " ");
}

function progressLabel(entry) {
    if (!entry) {
        return "";
    }

    if (entry.kind === "anime") {
        var totalEpisodes = entry.totalEpisodes || "?";
        return "EP " + entry.progress + " / " + totalEpisodes;
    }

    var totalChapters = entry.totalChapters || "?";
    var totalVolumes = entry.totalVolumes || "?";
    return "CH " + entry.progress + " / " + totalChapters + "  VOL " + entry.progressVolumes + " / " + totalVolumes;
}

function scoreLabel(score) {
    if (!score) {
        return "--";
    }

    return Math.round(score * 10) / 10;
}

function accentFrom(colorString, fallback) {
    if (!colorString || typeof colorString !== "string") {
        return fallback;
    }

    return colorString;
}
