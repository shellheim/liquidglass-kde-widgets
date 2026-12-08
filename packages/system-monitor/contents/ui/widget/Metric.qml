import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string iconName: ""
    property string iconSet: "default"
    property real s: 1
    property real iconSize: 32 * s
    property string title: ""
    property string value: "—"
    property string detail: ""
    property color foreground: "transparent"
    property color progressColor: "transparent"
    property bool showBar: false
    property real progress: 0
    spacing: 3 * s

    RowLayout {
        Layout.fillWidth: true
        spacing: 8 * root.s
        SystemIcon {
            iconName: root.iconName
            iconSet: root.iconSet
            iconSize: root.iconSize
            Layout.alignment: Qt.AlignVCenter
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 0
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: Math.round(9 * root.s)
                text: root.value
                color: root.foreground
                font.pixelSize: 16 * root.s
                font.weight: Font.Medium
            }
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: root.title
                color: root.foreground
                opacity: colors.systemMonitorSecondaryTextOpacity
                font.pixelSize: 16 * root.s
            }
            Text {
                visible: root.detail.length > 0
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: root.detail
                color: root.foreground
                opacity: colors.systemMonitorTertiaryTextOpacity
                font.pixelSize: 9 * root.s
            }
        }
    }
    Rectangle {
        visible: root.showBar
        Layout.fillWidth: true
        Layout.preferredHeight: 4 * root.s
        Layout.topMargin: 5 * root.s
        radius: height / 2
        color: Qt.rgba(root.progressColor.r, root.progressColor.g, root.progressColor.b, colors.systemMonitorProgressTrackOpacity)

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.progress))
            height: parent.height
            radius: parent.radius
            color: root.progressColor
        }
    }
}
