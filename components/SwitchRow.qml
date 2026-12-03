import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.qfield
import Theme

// A bold label with a switch; tapping the label toggles the switch too.
RowLayout {
    id: row

    property alias text: label.text
    property alias checked: toggle.checked

    signal toggled(bool checked)

    Layout.fillWidth: true

    Label {
        id: label
        Layout.fillWidth: true
        font: Theme.strongFont
        color: Theme.mainTextColor
        wrapMode: Text.WordWrap

        MouseArea {
            anchors.fill: parent
            onClicked: toggle.toggle()
        }
    }

    QfSwitch {
        id: toggle
        Layout.preferredWidth: implicitContentWidth
        onToggled: row.toggled(checked)
    }
}
