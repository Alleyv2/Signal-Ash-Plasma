import QtQuick
import QtQuick.Controls
import org.kde.plasma.core as PlasmaCore

Rectangle {
    id: root
    color: "#0b0d11"

    Image {
        anchors.fill: parent
        source: "images/background.png"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.78
    }

    Rectangle {
        anchors.fill: parent
        color: "#0b0d11"
        opacity: 0.25
    }

    Rectangle {
        id: signal
        width: 2
        height: 76
        color: "#708493"
        anchors.left: parent.left
        anchors.leftMargin: Math.round(parent.width * 0.085)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(parent.height * 0.11)
    }

    Column {
        anchors.left: signal.right
        anchors.leftMargin: 18
        anchors.verticalCenter: signal.verticalCenter
        spacing: 5

        Text {
            text: "SIGNAL / ASH"
            color: "#d8dde3"
            font.family: "Noto Sans"
            font.pixelSize: 18
            font.letterSpacing: 3.2
            font.weight: Font.DemiBold
        }
        Text {
            text: "WINTER TRANSMISSION"
            color: "#7d8792"
            font.family: "Noto Sans"
            font.pixelSize: 9
            font.letterSpacing: 2.0
        }
    }

    Rectangle {
        id: progressTrack
        width: Math.min(340, parent.width * 0.26)
        height: 1
        anchors.left: signal.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 48
        color: "#2a3038"

        Rectangle {
            height: 1
            width: progressTrack.width * Math.max(0.08, Math.min(1, (stage + 1) / 6))
            color: "#708493"
            Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
        }
    }

    property int stage
}
