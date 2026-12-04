pragma Translator: FeelGoodPulse

import QtQuick
import QtMultimedia

// Plays WAV files through SoundEffect (low latency, mobile) and everything else,
// including MP3 and desktop playback, through MediaPlayer. Only the backend
// needed for the file is created.
QtObject {
    id: player

    property url source
    property real volume: 1.0

    // SoundEffect blocks the UI thread for about 100 ms on every play() on
    // desktop, which freezes digitizing, so it is only used on mobile.
    readonly property bool mobile: Qt.platform.os === "android" || Qt.platform.os === "ios"
    readonly property bool usesEffect: mobile && /\.wav$/i.test(source.toString())

    // set while a play() request waits for the media to load
    property bool pending: false

    property var effect: null
    property var media: null

    signal playbackFailed(string message)

    property Component effectComponent: Component {
        SoundEffect {
            onStatusChanged: {
                if (status === SoundEffect.Ready && player.pending) {
                    player.pending = false;
                    volume = player.volume;
                    play();
                } else if (status === SoundEffect.Error && player.pending) {
                    player.pending = false;
                    player.playbackFailed(qsTranslate("FeelGoodPulse", "The file is not a valid WAV file."));
                }
            }
        }
    }

    property Component mediaComponent: Component {
        MediaPlayer {
            audioOutput: AudioOutput {}

            onPlaybackStateChanged: {
                if (playbackState === MediaPlayer.PlayingState)
                    player.pending = false;
            }

            onErrorOccurred: function (error, errorString) {
                if (player.pending) {
                    player.pending = false;
                    player.playbackFailed(errorString !== "" ? errorString : qsTranslate("FeelGoodPulse", "This audio file cannot be played."));
                }
            }
        }
    }

    function setup() {
        pending = false;
        if (effect) {
            effect.destroy();
            effect = null;
        }
        if (media) {
            media.destroy();
            media = null;
        }
        if (source.toString() === "")
            return;
        if (usesEffect)
            effect = effectComponent.createObject(player, {
                "source": source
            });
        else
            media = mediaComponent.createObject(player, {
                "source": source
            });
    }

    Component.onCompleted: setup()
    onSourceChanged: setup()

    function play() {
        if (usesEffect) {
            if (!effect)
                return;
            effect.volume = volume;
            if (effect.status === SoundEffect.Ready) {
                effect.play();
            } else if (effect.status === SoundEffect.Error) {
                playbackFailed(qsTranslate("FeelGoodPulse", "The file is not a valid WAV file."));
            } else {
                pending = true;
            }
        } else {
            if (!media)
                return;
            media.audioOutput.volume = volume;
            if (media.error !== MediaPlayer.NoError) {
                playbackFailed(media.errorString);
                return;
            }
            pending = true;
            media.stop();
            media.play();
        }
    }

    function stop() {
        pending = false;
        if (effect)
            effect.stop();
        if (media)
            media.stop();
    }
}
