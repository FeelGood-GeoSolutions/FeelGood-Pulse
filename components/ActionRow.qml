pragma Translator: FeelGoodPulse

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.qfield
import Theme

// One action in the list: title, current choices and quick on/off toggles.
Rectangle {
    id: card

    property var action: null
    // The main plugin item (catalog, cfg(), setCfg(), editAction() ...)
    property var feedback: null

    // Re-read whenever the configuration changes
    readonly property var c: {
        feedback.cfgRevision;
        return feedback.cfg(action.id);
    }

    height: 64
    radius: 4
    color: Qt.rgba(Theme.mainColor.r, Theme.mainColor.g, Theme.mainColor.b, 0.05)

    Paths {
        id: paths
    }

    function soundLabel() {
        if (!c.soundEnabled)
            return qsTranslate("FeelGoodPulse", "off");
        if (c.sound !== "custom")
            return feedback.catalog.soundById(c.sound).name;
        return c.customPath !== "" ? paths.fileName(c.customPath) : qsTranslate("FeelGoodPulse", "no file");
    }

    function hapticLabel() {
        return c.hapticEnabled ? feedback.catalog.patternById(c.haptic).name : qsTranslate("FeelGoodPulse", "off");
    }

    MouseArea {
        anchors.fill: parent
        onClicked: card.feedback.editAction(card.action.id)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 4
        spacing: 4

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: card.action.title
                font: Theme.defaultFont
                color: Theme.mainTextColor
                elide: Text.ElideRight
            }
            Label {
                Layout.fillWidth: true
                text: qsTranslate("FeelGoodPulse", "Sound: %1  ·  Vibration: %2").arg(card.soundLabel()).arg(card.hapticLabel())
                font: Theme.tipFont
                color: Theme.secondaryTextColor
                elide: Text.ElideRight
            }
        }

        QfToolButton {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            iconSource: Qt.resolvedUrl(card.c.soundEnabled ? "../icons/sound_on.svg" : "../icons/sound_off.svg")
            iconColor: card.c.soundEnabled ? Theme.mainColor : Theme.secondaryTextColor
            bgcolor: "transparent"
            opacity: card.c.soundEnabled ? 1 : 0.6
            onClicked: card.feedback.setCfg(card.action.id, "soundEnabled", !card.c.soundEnabled)
        }

        QfToolButton {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            iconSource: Qt.resolvedUrl("../icons/vibrate.svg")
            iconColor: card.c.hapticEnabled ? Theme.mainColor : Theme.secondaryTextColor
            bgcolor: "transparent"
            opacity: card.c.hapticEnabled ? 1 : 0.6
            onClicked: card.feedback.setCfg(card.action.id, "hapticEnabled", !card.c.hapticEnabled)
        }
    }
}
