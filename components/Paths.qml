import QtQuick

// File path helpers shared by the player, the file picker and the editor.
// Paths use forward slashes internally, also on Windows.
QtObject {
    function normalize(path) {
        return (path || "").replace(/\\/g, "/");
    }

    function isSoundFile(path) {
        return /\.(wav|mp3)$/i.test(path || "");
    }

    function fileName(path) {
        var p = normalize(path);
        return p.substring(p.lastIndexOf("/") + 1);
    }

    function dirName(path) {
        var p = normalize(path);
        return p.substring(0, p.lastIndexOf("/"));
    }

    // Last folder name of a path, or the path itself for a root such as "C:/"
    function folderLabel(path) {
        var p = normalize(path).replace(/\/$/, "");
        var name = p.substring(p.lastIndexOf("/") + 1);
        return name === "" ? p : name;
    }

    function toUrl(path) {
        var parts = normalize(path).split("/");
        for (var i = 0; i < parts.length; i++) {
            if (!(i === 0 && /^[A-Za-z]:$/.test(parts[i])))
                parts[i] = encodeURIComponent(parts[i]);
        }
        var p = parts.join("/");
        return /^[A-Za-z]:/.test(p) ? "file:///" + p : "file://" + p;
    }

    function toPath(url) {
        var s = decodeURIComponent(url.toString());
        if (s.indexOf("file:///") === 0) {
            s = s.substring(7);
            if (/^\/[A-Za-z]:/.test(s))
                s = s.substring(1);
        } else if (s.indexOf("file://") === 0) {
            s = s.substring(7);
        }
        return s;
    }
}
