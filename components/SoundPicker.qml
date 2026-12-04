pragma Translator: FeelGoodPulse

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtCore
import Qt.labs.folderlistmodel

import org.qfield
import Theme

// Minimal file picker for WAV and MP3 files. Works with plain file system paths, so it
// behaves the same on Android (internal storage, SD cards) and on desktop.
FeedbackPopup {
    id: picker

    property string currentPath: ""
    property string selectedPath: ""
    property string statusText: ""

    // Emitted with the absolute path of the chosen file
    signal fileChosen(string path)

    title: qsTranslate("FeelGoodPulse", "Choose a sound file")
    modal: true

    Paths {
        id: paths
    }

    function storageRoots() {
        var list = [];
        function add(p) {
            if (p && list.indexOf(p) === -1)
                list.push(p);
        }
        // QField's own root view: favorites, app folder and external storage
        rootsModel.resetToRoot();
        for (var i = 0; i < rootsModel.rowCount(); i++)
            add(rootsModel.get(i).path);
        add(platformUtilities.applicationDirectory());
        var kinds = [StandardPaths.MusicLocation, StandardPaths.DownloadLocation, StandardPaths.DocumentsLocation, StandardPaths.HomeLocation];
        for (var k = 0; k < kinds.length; k++) {
            var found = StandardPaths.standardLocations(kinds[k]);
            for (var j = 0; j < found.length; j++)
                add(paths.toPath(found[j]));
        }
        return list;
    }

    function navigate(path) {
        if (!path)
            return;
        currentPath = paths.normalize(path);
        folderModel.folder = paths.toUrl(currentPath);
    }

    function openAt(path) {
        platformUtilities.requestStoragePermission();
        selectedPath = "";
        statusText = "";
        preview.stop();
        var start = paths.isSoundFile(path) ? paths.dirName(path) : path;
        if (!start) {
            var roots = storageRoots();
            start = roots.length > 0 ? roots[0] : "";
        }
        navigate(start);
        open();
    }

    function selectFile(path) {
        selectedPath = path;
        statusText = "";
        preview.stop();
        preview.source = paths.toUrl(path);
        preview.play();
    }

    function goUp() {
        var parentUrl = folderModel.parentFolder.toString();
        if (parentUrl === "" || parentUrl === "file://")
            return;
        var p = paths.toPath(parentUrl);
        if (p !== currentPath)
            navigate(p);
    }

    function applyTypedPath() {
        var p = pathField.text.trim();
        if (p === "")
            return;
        if (paths.isSoundFile(p)) {
            selectFile(p);
            navigate(paths.dirName(p));
        } else {
            navigate(p);
        }
    }

    LocalFilesModel {
        id: rootsModel
    }

    AudioPlayer {
        id: preview
        onPlaybackFailed: function (message) {
            picker.statusText = qsTranslate("FeelGoodPulse", "This file cannot be played: %1").arg(message);
        }
    }

    FolderListModel {
        id: folderModel
        showDirs: true
        showDirsFirst: true
        showFiles: true
        showHidden: false
        showDotAndDotDot: false
        caseSensitive: false
        nameFilters: ["*.wav", "*.mp3"]
        folder: ""
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            QfToolButton {
                iconSource: Theme.getThemeVectorIcon("ic_arrow_back_black_24dp")
                iconColor: Theme.mainColor
                bgcolor: "transparent"
                onClicked: picker.goUp()
            }

            Label {
                Layout.fillWidth: true
                text: picker.currentPath
                font: Theme.tipFont
                color: Theme.secondaryTextColor
                elide: Text.ElideLeft
                wrapMode: Text.NoWrap
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: picker.visible ? picker.storageRoots() : []

                QfButton {
                    text: paths.folderLabel(modelData)
                    bgcolor: "transparent"
                    color: Theme.mainColor
                    borderColor: Theme.mainColor
                    onClicked: picker.navigate(modelData)
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.controlBackgroundColor
            border.color: Theme.controlBorderColor
            border.width: 1
            radius: 4
            clip: true

            ListView {
                id: fileList
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: folderModel
                ScrollBar.vertical: QfScrollBar {
                    verticalPadding: 15
                }

                delegate: Rectangle {
                    width: fileList.width
                    height: 44
                    color: {
                        if (!model.fileIsDir && model.filePath === picker.selectedPath)
                            return Qt.rgba(Theme.mainColor.r, Theme.mainColor.g, Theme.mainColor.b, 0.18);
                        return index % 2 === 0 ? "transparent" : Qt.rgba(Theme.mainColor.r, Theme.mainColor.g, Theme.mainColor.b, 0.05);
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Item {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24

                            Label {
                                visible: model.fileIsDir
                                anchors.centerIn: parent
                                text: "📁"
                                font.pixelSize: 18
                            }

                            Image {
                                id: soundIcon
                                visible: false
                                anchors.fill: parent
                                source: Qt.resolvedUrl("../icons/sound_on.svg")
                                sourceSize: Qt.size(48, 48)
                            }

                            MultiEffect {
                                visible: !model.fileIsDir
                                anchors.fill: parent
                                source: soundIcon
                                colorization: 1.0
                                colorizationColor: Theme.mainColor
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            text: model.fileName
                            font: Theme.defaultFont
                            color: model.fileIsDir ? Theme.mainColor : Theme.mainTextColor
                            elide: Text.ElideMiddle
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (model.fileIsDir)
                                picker.navigate(model.filePath);
                            else
                                picker.selectFile(model.filePath);
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    width: parent.width - 40
                    visible: folderModel.count === 0
                    text: qsTranslate("FeelGoodPulse", "No WAV or MP3 files or folders here. Use the shortcuts above or type a path below.")
                    font: Theme.tipFont
                    color: Theme.secondaryTextColor
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            QfTextField {
                id: pathField
                Layout.fillWidth: true
                placeholderText: qsTranslate("FeelGoodPulse", "Type a folder or .wav/.mp3 file path")
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase | Qt.ImhUrlCharactersOnly
                onAccepted: picker.applyTypedPath()
            }

            QfToolButton {
                iconSource: Theme.getThemeVectorIcon("ic_arrow_forward_black_24dp")
                iconColor: Theme.mainColor
                bgcolor: "transparent"
                onClicked: picker.applyTypedPath()
            }
        }

        Label {
            Layout.fillWidth: true
            visible: picker.statusText !== "" || picker.selectedPath !== ""
            text: picker.statusText !== "" ? picker.statusText : picker.selectedPath
            font: Theme.tipFont
            color: picker.statusText !== "" ? "#e74c3c" : Theme.mainTextColor
            wrapMode: Text.WrapAnywhere
            elide: Text.ElideLeft
            maximumLineCount: 2
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            QfButton {
                Layout.fillWidth: true
                text: qsTranslate("FeelGoodPulse", "Preview")
                enabled: picker.selectedPath !== ""
                bgcolor: "transparent"
                color: Theme.mainColor
                onClicked: picker.selectFile(picker.selectedPath)
            }

            QfButton {
                Layout.fillWidth: true
                text: qsTranslate("FeelGoodPulse", "Use this sound")
                enabled: picker.selectedPath !== "" && picker.statusText === ""
                onClicked: {
                    picker.fileChosen(picker.selectedPath);
                    picker.close();
                }
            }
        }
    }
}
