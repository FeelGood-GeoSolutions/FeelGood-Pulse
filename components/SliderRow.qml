import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.qfield
import Theme

// A label followed by a slider. QfSlider has no implicit height inside
// layouts, hence the explicit one.
RowLayout {
    id: row

    property alias text: label.text
    property alias from: slider.from
    property alias to: slider.to
    property alias stepSize: slider.stepSize
    property alias suffixText: slider.suffixText
    property alias value: slider.value

    signal moved(real value)

    Layout.fillWidth: true
    spacing: 8

    Label {
        id: label
        font: Theme.defaultFont
        color: Theme.mainTextColor
    }

    QfSlider {
        id: slider
        Layout.fillWidth: true
        Layout.preferredHeight: 40
        onMoved: row.moved(value)
    }
}
