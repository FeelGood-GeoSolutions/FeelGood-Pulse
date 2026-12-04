pragma Translator: FeelGoodPulse

import QtQuick

// Static description of everything the plugin can give feedback for.
QtObject {
    // Bundled sounds (files live in ../sounds/<id>.wav)
    readonly property var sounds: [
        { id: "success",      name: qsTranslate("FeelGoodPulse", "Success") },
        { id: "attention",    name: qsTranslate("FeelGoodPulse", "Attention") },
        { id: "acknowledged", name: qsTranslate("FeelGoodPulse", "Acknowledged") },
        { id: "blip",         name: qsTranslate("FeelGoodPulse", "Blip") },
        { id: "denied",       name: qsTranslate("FeelGoodPulse", "Denied") },
        { id: "ding",         name: qsTranslate("FeelGoodPulse", "Ding") },
        { id: "pop",          name: qsTranslate("FeelGoodPulse", "Pop") },
        { id: "sparkle",      name: qsTranslate("FeelGoodPulse", "Sparkle") },
        { id: "fanfare",      name: qsTranslate("FeelGoodPulse", "Fanfare") },
        { id: "game_start",   name: qsTranslate("FeelGoodPulse", "Game start") },
        { id: "winner",       name: qsTranslate("FeelGoodPulse", "Winner") }
    ]

    // Vibration patterns, alternating vibrate / pause durations in milliseconds
    readonly property var patterns: [
        { id: "tick",    name: qsTranslate("FeelGoodPulse", "Tick"),         steps: [20] },
        { id: "short",   name: qsTranslate("FeelGoodPulse", "Short"),        steps: [50] },
        { id: "medium",  name: qsTranslate("FeelGoodPulse", "Medium"),       steps: [120] },
        { id: "long",    name: qsTranslate("FeelGoodPulse", "Long"),         steps: [300] },
        { id: "double",  name: qsTranslate("FeelGoodPulse", "Double pulse"), steps: [50, 80, 50] },
        { id: "triple",  name: qsTranslate("FeelGoodPulse", "Triple pulse"), steps: [40, 70, 40, 70, 40] },
        { id: "warning", name: qsTranslate("FeelGoodPulse", "Warning"),      steps: [250, 120, 250] },
        { id: "error",   name: qsTranslate("FeelGoodPulse", "Error"),        steps: [90, 60, 90, 60, 90, 60, 350] }
    ]

    readonly property var groups: [
        { id: "digitizing", name: qsTranslate("FeelGoodPulse", "Digitizing") },
        { id: "features",   name: qsTranslate("FeelGoodPulse", "Features") },
        { id: "gnss",       name: qsTranslate("FeelGoodPulse", "Positioning") },
        { id: "tracking",   name: qsTranslate("FeelGoodPulse", "Tracking") },
        { id: "cloud",      name: qsTranslate("FeelGoodPulse", "QFieldCloud") },
        { id: "app",        name: qsTranslate("FeelGoodPulse", "Application") }
    ]

    // sound / haptic: suggested choice, preselected when the user switches the
    // action on. Everything is off by default; "" falls back to the first sound
    // or the "short" pattern.
    readonly property var actions: [
        { id: "vertexAdded", group: "digitizing", title: qsTranslate("FeelGoodPulse", "Vertex added"),
          description: qsTranslate("FeelGoodPulse", "A vertex is added to the line or polygon being digitized or measured."),
          sound: "", haptic: "tick" },
        { id: "vertexRemoved", group: "digitizing", title: qsTranslate("FeelGoodPulse", "Vertex removed"),
          description: qsTranslate("FeelGoodPulse", "The last vertex is removed (undo) while digitizing or measuring."),
          sound: "", haptic: "short" },
        { id: "geometryConfirmed", group: "digitizing", title: qsTranslate("FeelGoodPulse", "Geometry confirmed"),
          description: qsTranslate("FeelGoodPulse", "You finished capturing: a single point was placed, or you confirmed a finished line or polygon."),
          sound: "success", haptic: "double" },
        { id: "digitizingCancelled", group: "digitizing", title: qsTranslate("FeelGoodPulse", "Digitizing cancelled"),
          description: qsTranslate("FeelGoodPulse", "The geometry being digitized is discarded."),
          sound: "", haptic: "medium" },

        { id: "featureSaved", group: "features", title: qsTranslate("FeelGoodPulse", "Feature saved"),
          description: qsTranslate("FeelGoodPulse", "A new feature or edited attributes are saved from the feature form."),
          sound: "success", haptic: "double" },
        { id: "featureDiscarded", group: "features", title: qsTranslate("FeelGoodPulse", "Feature form discarded"),
          description: qsTranslate("FeelGoodPulse", "Changes in the feature form are discarded."),
          sound: "", haptic: "medium" },
        { id: "featureSaveBlocked", group: "features", title: qsTranslate("FeelGoodPulse", "Feature not saved (invalid fields)"),
          description: qsTranslate("FeelGoodPulse", "You tapped Save, but QField refused because a field breaks its rules, for example a required field is empty."),
          sound: "attention", haptic: "error" },
        { id: "featureIdentified", group: "features", title: qsTranslate("FeelGoodPulse", "Feature identified"),
          description: qsTranslate("FeelGoodPulse", "You tapped the map and QField opened the information (attributes) of the features found there."),
          sound: "", haptic: "tick" },

        { id: "gnssConnected", group: "gnss", title: qsTranslate("FeelGoodPulse", "GPS receiver connected"),
          description: qsTranslate("FeelGoodPulse", "Your GPS/GNSS receiver (the built-in one or an external device) has connected to QField and is ready to provide positions."),
          sound: "success", haptic: "double" },
        { id: "gnssDisconnected", group: "gnss", title: qsTranslate("FeelGoodPulse", "GPS receiver disconnected"),
          description: qsTranslate("FeelGoodPulse", "The connection to your GPS/GNSS receiver was lost, for example because an external device was switched off or went out of Bluetooth range."),
          sound: "attention", haptic: "warning" },
        { id: "fixAcquired", group: "gnss", title: qsTranslate("FeelGoodPulse", "GPS position found"),
          description: qsTranslate("FeelGoodPulse", "The receiver has found its position (a \"fix\") after not having one. You can now rely on the location shown on the map."),
          sound: "success", haptic: "short" },
        { id: "fixLost", group: "gnss", title: qsTranslate("FeelGoodPulse", "GPS position lost"),
          description: qsTranslate("FeelGoodPulse", "The receiver can no longer determine its position, for example under dense tree cover or between buildings. Points you capture now would be unreliable."),
          sound: "attention", haptic: "warning" },
        { id: "rtkFixed", group: "gnss", title: qsTranslate("FeelGoodPulse", "Centimeter precision reached (RTK fixed)"),
          description: qsTranslate("FeelGoodPulse", "The receiver reached its most precise mode, called an RTK fixed solution, usually accurate to 1–2 cm. This only applies to RTK-capable external receivers that receive correction data."),
          sound: "success", haptic: "double" },
        { id: "rtkLost", group: "gnss", title: qsTranslate("FeelGoodPulse", "Centimeter precision lost (RTK fixed)"),
          description: qsTranslate("FeelGoodPulse", "The receiver dropped out of its most precise RTK fixed mode, so positions are likely less accurate now. Wait for it to recover before capturing precise points."),
          sound: "attention", haptic: "error" },
        { id: "accuracyReached", group: "gnss", title: qsTranslate("FeelGoodPulse", "Accuracy target reached"),
          description: qsTranslate("FeelGoodPulse", "The receiver reports how far off its position may be (the accuracy, in centimeters; smaller is better). This plays once as soon as it becomes as good as or better than your accuracy target from the General tab, so you know when it is good enough to capture a point. It re-arms once the accuracy gets clearly worse again."),
          sound: "success", haptic: "short" },
        { id: "ntripConnected", group: "gnss", title: qsTranslate("FeelGoodPulse", "Correction data connected (NTRIP)"),
          description: qsTranslate("FeelGoodPulse", "QField is now receiving correction data over the internet (NTRIP) that lets an RTK receiver reach centimeter accuracy."),
          sound: "", haptic: "short" },
        { id: "ntripLost", group: "gnss", title: qsTranslate("FeelGoodPulse", "Correction data lost (NTRIP)"),
          description: qsTranslate("FeelGoodPulse", "The stream of correction data (NTRIP) stopped, for example because of a lost mobile connection. The receiver will fall back to lower accuracy."),
          sound: "attention", haptic: "warning" },

        { id: "trackingStarted", group: "tracking", title: qsTranslate("FeelGoodPulse", "Tracking started"),
          description: qsTranslate("FeelGoodPulse", "QField starts recording your movement as a line on a layer (position tracking)."),
          sound: "", haptic: "medium" },
        { id: "trackingStopped", group: "tracking", title: qsTranslate("FeelGoodPulse", "Tracking stopped"),
          description: qsTranslate("FeelGoodPulse", "QField stops recording your movement on a layer."),
          sound: "", haptic: "medium" },

        { id: "cloudSyncDone", group: "cloud", title: qsTranslate("FeelGoodPulse", "Synchronization finished"),
          description: qsTranslate("FeelGoodPulse", "Your changes were uploaded to QFieldCloud, or a project was downloaded from it, successfully."),
          sound: "success", haptic: "double" },
        { id: "cloudSyncFailed", group: "cloud", title: qsTranslate("FeelGoodPulse", "Synchronization failed"),
          description: qsTranslate("FeelGoodPulse", "Uploading changes to QFieldCloud or downloading a project failed, for example because of a poor connection. Try again later."),
          sound: "attention", haptic: "error" },

        { id: "projectLoaded", group: "app", title: qsTranslate("FeelGoodPulse", "Project loaded"),
          description: qsTranslate("FeelGoodPulse", "A project finished opening."),
          sound: "", haptic: "short" },
        { id: "modeChanged", group: "app", title: qsTranslate("FeelGoodPulse", "Map mode changed"),
          description: qsTranslate("FeelGoodPulse", "You switched between the map modes: browsing/identifying, digitizing (capturing data) or measuring."),
          sound: "", haptic: "tick" },
        { id: "layerChanged", group: "app", title: qsTranslate("FeelGoodPulse", "Active layer changed"),
          description: qsTranslate("FeelGoodPulse", "You selected a different layer to capture new data into."),
          sound: "", haptic: "tick" },
        { id: "screenLockChanged", group: "app", title: qsTranslate("FeelGoodPulse", "Screen lock toggled"),
          description: qsTranslate("FeelGoodPulse", "QField's screen lock, which prevents accidental touches, was switched on or off."),
          sound: "", haptic: "medium" },
        { id: "layoutPrinted", group: "app", title: qsTranslate("FeelGoodPulse", "Layout export finished"),
          description: qsTranslate("FeelGoodPulse", "A print layout (for example a PDF map) was exported successfully."),
          sound: "success", haptic: "double" }
    ]

    function indexById(list, id) {
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === id)
                return i;
        }
        return -1;
    }

    function byId(list, id) {
        var i = indexById(list, id);
        return i >= 0 ? list[i] : null;
    }

    function actionById(id) {
        return byId(actions, id);
    }

    function patternById(id) {
        return byId(patterns, id);
    }

    function soundById(id) {
        return byId(sounds, id);
    }
}
