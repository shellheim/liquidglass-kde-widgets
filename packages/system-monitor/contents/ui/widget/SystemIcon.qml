import QtQuick

Item {
    id: iconItem

    property string iconName: "monitor"
    property string iconSet: colors.systemMonitorIconSet
    property real iconSize: 28

    implicitWidth: iconSize
    implicitHeight: iconSize
    width: iconSize
    height: iconSize

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../icons/system-monitor/" + iconItem.iconSet + "/" + iconItem.iconName + ".png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}
