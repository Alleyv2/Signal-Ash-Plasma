import QtMultimedia
import QtQuick
import QtWebSockets
import Qt.labs.folderlistmodel
import org.kde.kwindowsystem
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

WallpaperItem {
    id: root

    readonly property real scaleFactor: Math.max(0.72, height / 1080)
    readonly property bool desktopActive: environmentReady && visible && (KWindowSystem.showingDesktop || !windowTasks.activeTask.valid)
    readonly property var scenes: [
        Qt.resolvedUrl("../images/scenes/01-winter-street.png"),
        Qt.resolvedUrl("../images/scenes/02-tram-stop.png"),
        Qt.resolvedUrl("../images/scenes/03-gallery-courtyard.png"),
        Qt.resolvedUrl("../images/scenes/04-frozen-river.png"),
        Qt.resolvedUrl("../images/scenes/05-night-courtyard.png")
    ]
    property bool environmentReady: false
    property bool musicMuted: false
    property real musicLevel: 0.18
    property int currentScene: 0
    property int pendingScene: 0

    function switchScene(index) {
        if (sceneTransition.running || index === currentScene)
            return;

        pendingScene = (index + scenes.length) % scenes.length;
        nextScene.source = scenes[pendingScene];
        sceneTransition.restart();
    }

    function stepScene(direction) {
        switchScene(currentScene + direction);
    }

    function syncPlayback() {
        if (desktopActive) {
            fadePauseTimer.stop();
            if (currentScene === 0)
                livingMedia.play();
            else
                livingMedia.pause();
            if (desktopMusic.count > 0)
                soundtrack.play();
        } else {
            livingMedia.pause();
            fadePauseTimer.restart();
        }
    }

    function handleControl(message) {
        var parts = message.split(":");
        if (parts[0] === "scene" && parts.length >= 2) {
            switchScene(Number(parts[1]));
        } else if (parts[0] === "mute" && parts.length >= 2) {
            musicMuted = parts[1] === "1";
        } else if (parts[0] === "volume" && parts.length >= 2) {
            musicLevel = Math.max(0.06, Math.min(0.36, Number(parts[1])));
            musicMuted = false;
        } else if (parts[0] === "sync" && parts.length >= 4) {
            musicMuted = parts[2] === "1";
            musicLevel = Math.max(0.06, Math.min(0.36, Number(parts[3])));
            switchScene(Number(parts[1]));
        }
    }

    function applyConfiguration() {
        var rawScene = Number(configuration.SceneIndex);
        var rawVolume = Number(configuration.MusicVolume);
        var configuredScene = isNaN(rawScene) ? 0 : Math.max(0, Math.min(scenes.length - 1, rawScene));
        var configuredVolume = isNaN(rawVolume) ? 0.18 : Math.max(0.06, Math.min(0.36, rawVolume));
        musicMuted = Boolean(configuration.MusicMuted);
        musicLevel = configuredVolume;
        if (configuredScene !== currentScene)
            switchScene(configuredScene);
    }

    Component.onCompleted: {
        var initialScene = Number(configuration.SceneIndex);
        currentScene = isNaN(initialScene) ? 0 : Math.max(0, Math.min(scenes.length - 1, initialScene));
        pendingScene = currentScene;
        applyConfiguration();
        syncPlayback();
    }
    onDesktopActiveChanged: syncPlayback()

    Connections {
        target: root.configuration

        function onSceneIndexChanged() {
            root.applyConfiguration();
        }

        function onMusicMutedChanged() {
            root.applyConfiguration();
        }

        function onMusicVolumeChanged() {
            root.applyConfiguration();
        }
    }

    WebSocket {
        id: controllerSocket

        url: "ws://127.0.0.1:43827"
        active: true
        onTextMessageReceived: function(message) {
            root.handleControl(message);
        }
        onStatusChanged: function(status) {
            if (status === WebSocket.Error || status === WebSocket.Closed)
                reconnectTimer.restart();
        }
    }

    Timer {
        id: reconnectTimer

        interval: 1200
        repeat: false
        onTriggered: {
            controllerSocket.active = false;
            controllerSocket.active = true;
        }
    }

    TaskManager.TasksModel {
        id: windowTasks

        filterByCurrentVirtualDesktop: true
    }

    Timer {
        interval: 4200
        running: true
        onTriggered: root.environmentReady = true
    }

    Item {
        anchors.fill: parent

        Image {
            id: currentImage

            anchors.fill: parent
            source: root.scenes[root.currentScene]
            sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            smooth: true
            asynchronous: true
        }

        Image {
            id: nextScene

            anchors.fill: parent
            source: root.scenes[root.pendingScene]
            sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            smooth: true
            asynchronous: true
            opacity: 0
        }

        VideoOutput {
            id: livingVideo

            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectCrop
            opacity: root.currentScene === 0 && !sceneTransition.running ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 650
                    easing.type: Easing.InOutCubic
                }
            }
        }

    }

    NumberAnimation {
        id: sceneTransition

        target: nextScene
        property: "opacity"
        from: 0
        to: 1
        duration: 2100
        easing.type: Easing.InOutCubic
        onFinished: {
            root.currentScene = root.pendingScene;
            nextScene.opacity = 0;
            root.configuration.SceneIndex = root.currentScene;
            root.configuration.writeConfig();
            root.syncPlayback();
        }
    }

    MediaPlayer {
        id: livingMedia

        source: Qt.resolvedUrl("../media/signal-ash-living.mp4")
        videoOutput: livingVideo
        loops: MediaPlayer.Infinite
    }

    AudioOutput {
        id: musicOutput

        volume: root.desktopActive && !root.musicMuted ? root.musicLevel : 0

        Behavior on volume {
            NumberAnimation {
                duration: 420
                easing.type: Easing.OutCubic
            }

        }

    }

    FolderListModel {
        id: desktopMusic

        folder: Qt.resolvedUrl("../media")
        nameFilters: ["music.mp3"]
        showDirs: false
        showOnlyReadable: true
    }

    MediaPlayer {
        id: soundtrack

        source: desktopMusic.count > 0 ? desktopMusic.get(0, "fileUrl") : ""
        audioOutput: musicOutput
        loops: MediaPlayer.Infinite
        onSourceChanged: {
            if (root.desktopActive && source.toString() !== "")
                play();
        }
    }

    Timer {
        id: fadePauseTimer

        interval: 460
        onTriggered: soundtrack.pause()
    }

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#6a080b10"
            }

            GradientStop {
                position: 0.48
                color: "#18090c10"
            }

            GradientStop {
                position: 1
                color: "#87070a0e"
            }

        }

    }

    Item {
        id: snowfall

        anchors.fill: parent
        clip: true

        Repeater {
            model: 22

            delegate: Rectangle {
                id: farFlake

                required property int index
                property real phase: ((index * 37) % 101) / 101
                property real baseX: ((index * 83 + 29) % 997) / 997 * root.width
                property real drift: (10 + (index * 7) % 24) * root.scaleFactor
                property int fallDuration: 15000 + (index * 911) % 9000
                property real initialY: -24 * root.scaleFactor + phase * (root.height + 48 * root.scaleFactor)

                width: (1.2 + (index % 3) * 0.45) * root.scaleFactor
                height: width
                radius: width / 2
                color: "#dfe7ec"
                opacity: 0.18 + (index % 4) * 0.055
                x: baseX + Math.sin((y / Math.max(1, root.height)) * 6.283 + phase * 5) * drift

                SequentialAnimation on y {
                    running: root.desktopActive
                    loops: Animation.Infinite

                    NumberAnimation {
                        from: farFlake.initialY
                        to: root.height + 30 * root.scaleFactor
                        duration: Math.max(900, farFlake.fallDuration * (1 - farFlake.phase))
                        easing.type: Easing.Linear
                    }

                    PropertyAction {
                        value: -30 * root.scaleFactor
                    }

                    NumberAnimation {
                        to: root.height + 30 * root.scaleFactor
                        duration: farFlake.fallDuration
                        easing.type: Easing.Linear
                    }

                }

            }

        }

        Repeater {
            model: 10

            delegate: Rectangle {
                id: nearFlake

                required property int index
                property real phase: ((index * 61 + 17) % 103) / 103
                property real baseX: ((index * 137 + 71) % 991) / 991 * root.width
                property real drift: (22 + (index * 11) % 38) * root.scaleFactor
                property int fallDuration: 10500 + (index * 733) % 6500
                property real initialY: -32 * root.scaleFactor + phase * (root.height + 64 * root.scaleFactor)

                width: (2.1 + (index % 4) * 0.55) * root.scaleFactor
                height: width
                radius: width / 2
                color: "#edf2f5"
                opacity: 0.28 + (index % 3) * 0.08
                x: baseX + Math.sin((y / Math.max(1, root.height)) * 5.3 + phase * 7) * drift

                SequentialAnimation on y {
                    running: root.desktopActive
                    loops: Animation.Infinite

                    NumberAnimation {
                        from: nearFlake.initialY
                        to: root.height + 38 * root.scaleFactor
                        duration: Math.max(900, nearFlake.fallDuration * (1 - nearFlake.phase))
                        easing.type: Easing.Linear
                    }

                    PropertyAction {
                        value: -38 * root.scaleFactor
                    }

                    NumberAnimation {
                        to: root.height + 38 * root.scaleFactor
                        duration: nearFlake.fallDuration
                        easing.type: Easing.Linear
                    }

                }

            }

        }

    }

}
