import QtQuick
import QtQuick.Controls

import org.qfield
import Theme

// Common frame of every popup of the plugin: sized to the main window, with a
// page header. Put the content directly inside it.
QfPopup {
    id: root

    property var mainWindow: null
    property string title: ""

    default property alias content: body.data

    parent: mainWindow ? mainWindow.contentItem : null
    width: Math.min(580, Math.max(320, (mainWindow ? mainWindow.width : 640) - Theme.popupScreenEdgeHorizontalMargin))
    height: Math.max(300, (mainWindow ? mainWindow.height : 800) - 100)
    x: parent ? (parent.width - width) / 2 : 0
    y: parent ? (parent.height - height) / 2 : 0
    closePolicy: Popup.CloseOnEscape
    focus: visible

    Page {
        width: parent.width
        height: parent.height
        padding: 5

        header: QfPageHeader {
            title: root.title
            showBackButton: true
            showApplyButton: false
            showCancelButton: false
            backgroundFill: false
            onBack: root.close()
        }

        Item {
            id: body
            anchors.fill: parent
        }
    }
}
