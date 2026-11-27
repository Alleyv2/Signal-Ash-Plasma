import QtQuick
import QtQuick.Layouts
import QtCore
import QtWebSockets
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property int currentScene: 0
    property bool musicMuted: false
    property real musicLevel: 0.18
    readonly property real unit: Math.max(0.82, Math.min(1, width / 326, height / 38))
    readonly property string controlProgram: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/.local/bin/signal-ash-control"
    property var wallpaperClients: []

    function runControl(arguments) {
        executor.exec(controlProgram + " " + arguments);
    }

    function broadcast(message) {
        var activeClients = [];
        for (var i = 0; i < wallpaperClients.length; ++i) {
            if (wallpaperClients[i].status === WebSocket.Open) {
                wallpaperClients[i].sendTextMessage(message);
                activeClients.push(wallpaperClients[i]);
            }
        }
        wallpaperClients = activeClients;
    }

    function selectScene(index) {
        currentScene = (index + 5) % 5;
        broadcast("scene:" + currentScene);
        runControl("scene " + currentScene);
        sceneTimer.restart();
    }

    function setVolume(level) {
        musicLevel = Math.max(0.06, Math.min(0.36, level));
        musicMuted = false;
        broadcast("volume:" + musicLevel);
        broadcast("mute:0");
        volumePersistTimer.restart();
    }

    function adjustVolume(delta) {
        setVolume(musicLevel + delta);
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    WebSocketServer {
        id: controlServer

        host: "127.0.0.1"
        port: 43827
        listen: true
        onClientConnected: function(socket) {
            root.wallpaperClients = root.wallpaperClients.concat([socket]);
            socket.textMessageReceived.connect(function(message) {
                root.broadcast(message);
            });
            socket.sendTextMessage("sync:" + root.currentScene + ":" + (root.musicMuted ? 1 : 0) + ":" + root.musicLevel);
        }
    }

    Plasma5Support.DataSource {
        id: executor

        engine: "executable"
        connectedSources: []

        function exec(command) {
            disconnectSource(command);
            connectSource(command);
        }

        onNewData: function(source) {
            disconnectSource(source);
        }
    }

    Timer {
        id: sceneTimer

        interval: 180000
        running: true
        repeat: true
        onTriggered: root.selectScene(root.currentScene + 1)
    }

    Timer {
        id: volumePersistTimer

        interval: 220
        repeat: false
        onTriggered: root.runControl("volume " + Math.round(root.musicLevel * 100))
    }

    fullRepresentation: Item {
        implicitWidth: 326
        implicitHeight: 38
        clip: true

        Layout.minimumWidth: 326
        Layout.preferredWidth: 326
        Layout.maximumWidth: 326
        Layout.minimumHeight: 38
        Layout.preferredHeight: 38
        Layout.maximumHeight: 38

        Rectangle {
            id: card

            width: 326 * root.unit
            height: 38 * root.unit
            anchors.centerIn: parent
            color: controllerHover.hovered ? "#e60c1117" : "#bd0c1117"
            border.color: controllerHover.hovered ? "#735c6a75" : "#553f4b55"
            border.width: 1
            radius: 5 * root.unit

            Behavior on color {
                ColorAnimation { duration: 180 }
            }
        }

        Row {
            anchors.centerIn: card
            spacing: 12 * root.unit

            Repeater {
                model: 5

                delegate: Rectangle {
                    required property int index

                    width: index === root.currentScene ? 22 * root.unit : 7 * root.unit
                    height: 7 * root.unit
                    radius: height / 2
                    color: index === root.currentScene ? "#a5b4bf" : "#64717b"
                    opacity: dotMouse.containsMouse || index === root.currentScene ? 1 : 0.68

                    Behavior on width {
                        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
                    }

                    MouseArea {
                        id: dotMouse
                        anchors.fill: parent
                        anchors.margins: -6 * root.unit
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectScene(index)
                    }
                }
            }

            Rectangle {
                width: 1
                height: 18 * root.unit
                anchors.verticalCenter: parent.verticalCenter
                color: "#4d5963"
                opacity: 0.7
            }

            Text {
                text: root.musicMuted ? "OFF" : "SND"
                color: soundMouse.containsMouse ? "#d7dfe5" : (root.musicMuted ? "#69747d" : "#9cabb6")
                font.family: "Noto Sans"
                font.pixelSize: 8 * root.unit
                font.weight: Font.DemiBold
                font.letterSpacing: 1.5 * root.unit
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: soundMouse
                    anchors.fill: parent
                    anchors.margins: -7 * root.unit
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.musicMuted = !root.musicMuted;
                        root.broadcast("mute:" + (root.musicMuted ? 1 : 0));
                        root.runControl("mute " + (root.musicMuted ? 1 : 0));
                    }
                }
            }

            Text {
                text: "−"
                color: quieterMouse.containsMouse ? "#d7dfe5" : "#73808a"
                font.pixelSize: 16 * root.unit
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: quieterMouse
                    anchors.fill: parent
                    anchors.margins: -6 * root.unit
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.adjustVolume(-0.06)
                }
            }

            Item {
                id: volumeSlider

                width: 33 * root.unit
                height: 22 * root.unit
                anchors.verticalCenter: parent.verticalCenter

                Row {
                    spacing: 3 * root.unit
                    anchors.centerIn: parent

                    Repeater {
                        model: 6

                        delegate: Rectangle {
                            required property int index
                            width: 3 * root.unit
                            height: (5 + index * 1.5) * root.unit
                            radius: width / 2
                            color: !root.musicMuted && root.musicLevel + 0.01 >= (index + 1) * 0.06 ? "#9cabb6" : "#46515a"
                            anchors.bottom: parent.bottom

                            Behavior on color {
                                ColorAnimation { duration: 100 }
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    function applyPosition(pointerX) {
                        var ratio = Math.max(0, Math.min(1, pointerX / width));
                        root.setVolume(0.06 + ratio * 0.30);
                    }

                    onPressed: function(mouse) {
                        applyPosition(mouse.x);
                    }

                    onPositionChanged: function(mouse) {
                        if (pressed)
                            applyPosition(mouse.x);
                    }
                }
            }

            Text {
                text: "+"
                color: louderMouse.containsMouse ? "#d7dfe5" : "#73808a"
                font.pixelSize: 15 * root.unit
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: louderMouse
                    anchors.fill: parent
                    anchors.margins: -6 * root.unit
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.adjustVolume(0.06)
                }
            }
        }

        HoverHandler {
            id: controllerHover
        }
    }
}
