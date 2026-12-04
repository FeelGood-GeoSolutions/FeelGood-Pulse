import QtQuick

// Static description of everything the plugin can give feedback for.
QtObject {
    // Bundled sounds (files live in ../sounds/<id>.wav)
    readonly property var sounds: [
        { id: "success",      name: qsTr("Success") },
        { id: "attention",    name: qsTr("Attention") },
        { id: "acknowledged", name: qsTr("Acknowledged") },
        { id: "blip",         name: qsTr("Blip") },
        { id: "denied",       name: qsTr("Denied") },
        { id: "ding",         name: qsTr("Ding") },
        { id: "pop",          name: qsTr("Pop") },
        { id: "sparkle",      name: qsTr("Sparkle") },
        { id: "fanfare",      name: qsTr("Fanfare") },
        { id: "game_start",   name: qsTr("Game start") },
        { id: "winner",       name: qsTr("Winner") }
    ]

    // Vibration patterns, alternating vibrate / pause durations in milliseconds
    readonly property var patterns: [
        { id: "tick",    name: qsTr("Tick"),         steps: [20] },
        { id: "short",   name: qsTr("Short"),        steps: [50] },
        { id: "medium",  name: qsTr("Medium"),       steps: [120] },
        { id: "long",    name: qsTr("Long"),         steps: [300] },
        { id: "double",  name: qsTr("Double pulse"), steps: [50, 80, 50] },
        { id: "triple",  name: qsTr("Triple pulse"), steps: [40, 70, 40, 70, 40] },
        { id: "warning", name: qsTr("Warning"),      steps: [250, 120, 250] },
        { id: "error",   name: qsTr("Error"),        steps: [90, 60, 90, 60, 90, 60, 350] }
    ]

    readonly property var groups: [
        { id: "digitizing", name: qsTr("Digitizing") },
        { id: "features",   name: qsTr("Features") },
        { id: "gnss",       name: qsTr("Positioning") },
        { id: "tracking",   name: qsTr("Tracking") },
        { id: "cloud",      name: qsTr("QFieldCloud") },
        { id: "app",        name: qsTr("Application") }
    ]

    // sound / haptic: suggested choice, preselected when the user switches the
    // action on. Everything is off by default; "" falls back to the first sound
    // or the "short" pattern.
    readonly property var actions: [
        { id: "vertexAdded", group: "digitizing", title: qsTr("Vertex added"),
          description: qsTr("A vertex is added to the line or polygon being digitized or measured."),
          sound: "", haptic: "tick" },
        { id: "vertexRemoved", group: "digitizing", title: qsTr("Vertex removed"),
          description: qsTr("The last vertex is removed (undo) while digitizing or measuring."),
          sound: "", haptic: "short" },
        { id: "geometryConfirmed", group: "digitizing", title: qsTr("Geometry confirmed"),
          description: qsTr("You finished capturing: a single point was placed, or you confirmed a finished line or polygon."),
          sound: "success", haptic: "double" },
        { id: "digitizingCancelled", group: "digitizing", title: qsTr("Digitizing cancelled"),
          description: qsTr("The geometry being digitized is discarded."),
          sound: "", haptic: "medium" },

        { id: "featureSaved", group: "features", title: qsTr("Feature saved"),
          description: qsTr("A new feature or edited attributes are saved from the feature form."),
          sound: "success", haptic: "double" },
        { id: "featureDiscarded", group: "features", title: qsTr("Feature form discarded"),
          description: qsTr("Changes in the feature form are discarded."),
          sound: "", haptic: "medium" },
        { id: "featureSaveBlocked", group: "features", title: qsTr("Feature not saved (invalid fields)"),
          description: qsTr("You tapped Save, but QField refused because a field breaks its rules, for example a required field is empty."),
          sound: "attention", haptic: "error" },
        { id: "featureIdentified", group: "features", title: qsTr("Feature identified"),
          description: qsTr("You tapped the map and QField opened the information (attributes) of the features found there."),
          sound: "", haptic: "tick" },

        { id: "gnssConnected", group: "gnss", title: qsTr("GPS receiver connected"),
          description: qsTr("Your GPS/GNSS receiver (the built-in one or an external device) has connected to QField and is ready to provide positions."),
          sound: "success", haptic: "double" },
        { id: "gnssDisconnected", group: "gnss", title: qsTr("GPS receiver disconnected"),
          description: qsTr("The connection to your GPS/GNSS receiver was lost, for example because an external device was switched off or went out of Bluetooth range."),
          sound: "attention", haptic: "warning" },
        { id: "fixAcquired", group: "gnss", title: qsTr("GPS position found"),
          description: qsTr("The receiver has found its position (a \"fix\") after not having one. You can now rely on the location shown on the map."),
          sound: "success", haptic: "short" },
        { id: "fixLost", group: "gnss", title: qsTr("GPS position lost"),
          description: qsTr("The receiver can no longer determine its position, for example under dense tree cover or between buildings. Points you capture now would be unreliable."),
          sound: "attention", haptic: "warning" },
        { id: "rtkFixed", group: "gnss", title: qsTr("Centimeter precision reached (RTK fixed)"),
          description: qsTr("The receiver reached its most precise mode, called an RTK fixed solution, usually accurate to 1–2 cm. This only applies to RTK-capable external receivers that receive correction data."),
          sound: "success", haptic: "double" },
        { id: "rtkLost", group: "gnss", title: qsTr("Centimeter precision lost (RTK fixed)"),
          description: qsTr("The receiver dropped out of its most precise RTK fixed mode, so positions are likely less accurate now. Wait for it to recover before capturing precise points."),
          sound: "attention", haptic: "error" },
        { id: "accuracyReached", group: "gnss", title: qsTr("Accuracy target reached"),
          description: qsTr("The receiver reports how far off its position may be (the accuracy, in centimeters; smaller is better). This plays once as soon as it becomes as good as or better than your accuracy target from the General tab, so you know when it is good enough to capture a point. It re-arms once the accuracy gets clearly worse again."),
          sound: "success", haptic: "short" },
        { id: "ntripConnected", group: "gnss", title: qsTr("Correction data connected (NTRIP)"),
          description: qsTr("QField is now receiving correction data over the internet (NTRIP) that lets an RTK receiver reach centimeter accuracy."),
          sound: "", haptic: "short" },
        { id: "ntripLost", group: "gnss", title: qsTr("Correction data lost (NTRIP)"),
          description: qsTr("The stream of correction data (NTRIP) stopped, for example because of a lost mobile connection. The receiver will fall back to lower accuracy."),
          sound: "attention", haptic: "warning" },

        { id: "trackingStarted", group: "tracking", title: qsTr("Tracking started"),
          description: qsTr("QField starts recording your movement as a line on a layer (position tracking)."),
          sound: "", haptic: "medium" },
        { id: "trackingStopped", group: "tracking", title: qsTr("Tracking stopped"),
          description: qsTr("QField stops recording your movement on a layer."),
          sound: "", haptic: "medium" },

        { id: "cloudSyncDone", group: "cloud", title: qsTr("Synchronization finished"),
          description: qsTr("Your changes were uploaded to QFieldCloud, or a project was downloaded from it, successfully."),
          sound: "success", haptic: "double" },
        { id: "cloudSyncFailed", group: "cloud", title: qsTr("Synchronization failed"),
          description: qsTr("Uploading changes to QFieldCloud or downloading a project failed, for example because of a poor connection. Try again later."),
          sound: "attention", haptic: "error" },

        { id: "projectLoaded", group: "app", title: qsTr("Project loaded"),
          description: qsTr("A project finished opening."),
          sound: "", haptic: "short" },
        { id: "modeChanged", group: "app", title: qsTr("Map mode changed"),
          description: qsTr("You switched between the map modes: browsing/identifying, digitizing (capturing data) or measuring."),
          sound: "", haptic: "tick" },
        { id: "layerChanged", group: "app", title: qsTr("Active layer changed"),
          description: qsTr("You selected a different layer to capture new data into."),
          sound: "", haptic: "tick" },
        { id: "screenLockChanged", group: "app", title: qsTr("Screen lock toggled"),
          description: qsTr("QField's screen lock, which prevents accidental touches, was switched on or off."),
          sound: "", haptic: "medium" },
        { id: "layoutPrinted", group: "app", title: qsTr("Layout export finished"),
          description: qsTr("A print layout (for example a PDF map) was exported successfully."),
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
