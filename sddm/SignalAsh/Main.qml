import QtMultimedia
import QtQuick
import QtQuick.Window
import Qt.labs.folderlistmodel
import SddmComponents 2.0

Rectangle {
    id: root

    readonly property real s: Math.max(0.72, Screen.height / 1080)
    readonly property color ink: "#0a0d11"
    readonly property color panel: "#d90f1319"
    readonly property color steel: "#708493"
    readonly property color steelBright: "#9aabb7"
    readonly property color paper: "#d8dde3"
    readonly property color quiet: "#7b858f"
    readonly property color hairline: "#39434d"
    readonly property var scenes: [
        Qt.resolvedUrl("scenes/01-winter-street.png"),
        Qt.resolvedUrl("scenes/02-tram-stop.png"),
        Qt.resolvedUrl("scenes/03-gallery-courtyard.png"),
        Qt.resolvedUrl("scenes/04-frozen-river.png"),
        Qt.resolvedUrl("scenes/05-night-courtyard.png")
    ]
    property int sessionIndex: sessionModel && sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property int userIndex: userModel && userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int currentScene: 0
    property int pendingScene: 0
    property bool authenticating: false
    property bool musicMuted: false
    property real musicLevel: 0.42
    property string statusMessage: ""
    property real reveal: 0
    property real authSweep: 0
    property real typingFlash: 0

    function userCount() {
        return userModel && userModel.rowCount ? userModel.rowCount() : 0;
    }

    function sessionCount() {
        return sessionModel && sessionModel.rowCount ? sessionModel.rowCount() : 0;
    }

    function cycleUser() {
        if (userCount() > 0)
            userIndex = (userIndex + 1) % userCount();

        password.forceActiveFocus();
    }

    function cycleSession() {
        if (sessionCount() > 0)
            sessionIndex = (sessionIndex + 1) % sessionCount();

        password.forceActiveFocus();
    }

    function switchScene(index) {
        if (sceneTransition.running || index === currentScene)
            return;

        pendingScene = (index + scenes.length) % scenes.length;
        nextBackground.source = scenes[pendingScene];
        sceneTransition.restart();
        password.forceActiveFocus();
    }

    function stepScene(direction) {
        switchScene(currentScene + direction);
    }

    function adjustVolume(delta) {
        musicLevel = Math.max(0.10, Math.min(0.70, musicLevel + delta));
        musicMuted = false;
        password.forceActiveFocus();
    }

    function doLogin() {
        if (authenticating)
            return ;

        authenticating = true;
        statusMessage = "AUTHENTICATING";
        loginDelay.restart();
    }

    function sendLogin() {
        var loginName = userHelper.currentItem && userHelper.currentItem.loginName ? userHelper.currentItem.loginName : userModel.lastUser;
        sddm.login(loginName, password.text, sessionIndex);
    }

    width: Screen.width
    height: Screen.height
    color: "#0a0d11"
    Component.onCompleted: {
        entrance.start();
        focusTimer.start();
        livingMedia.play();
    }
    Component.onDestruction: {
        livingMedia.stop();
        soundtrack.stop();
    }

    ListView {
        id: userHelper

        model: userModel
        currentIndex: root.userIndex
        visible: false
        width: 1
        height: 1

        delegate: Item {
            property string displayName: model.realName || model.name || "USER"
            property string loginName: model.name || ""
        }

    }

    ListView {
        id: sessionHelper

        model: sessionModel
        currentIndex: root.sessionIndex
        visible: false
        width: 1
        height: 1

        delegate: Item {
            property string sessionName: model.name || "PLASMA"
        }

    }

    Item {
        id: livingScene

        anchors.fill: parent

        Image {
            id: background

            anchors.fill: parent
            source: root.scenes[root.currentScene]
            fillMode: Image.PreserveAspectCrop
            smooth: true
        }

        Image {
            id: nextBackground

            anchors.fill: parent
            source: root.scenes[root.pendingScene]
            fillMode: Image.PreserveAspectCrop
            smooth: true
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

        target: nextBackground
        property: "opacity"
        from: 0
        to: 1
        duration: 2100
        easing.type: Easing.InOutCubic
        onFinished: {
            root.currentScene = root.pendingScene;
            nextBackground.opacity = 0;
            if (root.currentScene === 0)
                livingMedia.play();
            else
                livingMedia.pause();
            sceneTimer.restart();
        }
    }

    Timer {
        id: sceneTimer

        interval: 180000
        running: true
        repeat: true
        onTriggered: root.stepScene(1)
    }

    MediaPlayer {
        id: livingMedia

        source: Qt.resolvedUrl("signal-ash-living.mp4")
        videoOutput: livingVideo
        autoPlay: true
        loops: MediaPlayer.Infinite
    }

    AudioOutput {
        id: soundtrackOutput

        volume: root.musicLevel
        muted: root.musicMuted

        Behavior on volume {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    FolderListModel {
        id: greeterMusic

        folder: Qt.resolvedUrl(".")
        nameFilters: ["music.mp3"]
        showDirs: false
        showOnlyReadable: true
    }

    MediaPlayer {
        id: soundtrack

        source: greeterMusic.count > 0 ? greeterMusic.get(0, "fileUrl") : ""
        audioOutput: soundtrackOutput
        autoPlay: true
        loops: MediaPlayer.Infinite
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
        opacity: root.reveal

        Repeater {
            model: 22

            delegate: Rectangle {
                id: farFlake

                required property int index
                property real phase: ((index * 37) % 101) / 101
                property real baseX: ((index * 83 + 29) % 997) / 997 * root.width
                property real drift: (10 + (index * 7) % 24) * root.s
                property int fallDuration: 15000 + (index * 911) % 9000
                property real initialY: -24 * root.s + phase * (root.height + 48 * root.s)

                width: (1.2 + (index % 3) * 0.45) * root.s
                height: width
                radius: width / 2
                color: "#dfe7ec"
                opacity: 0.18 + (index % 4) * 0.055
                x: baseX + Math.sin((y / Math.max(1, root.height)) * 6.283 + phase * 5) * drift

                SequentialAnimation on y {
                    running: true
                    loops: Animation.Infinite

                    NumberAnimation {
                        from: farFlake.initialY
                        to: root.height + 30 * root.s
                        duration: Math.max(800, farFlake.fallDuration * (1 - farFlake.phase))
                        easing.type: Easing.Linear
                    }

                    PropertyAction {
                        value: -30 * root.s
                    }

                    NumberAnimation {
                        to: root.height + 30 * root.s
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
                property real drift: (22 + (index * 11) % 38) * root.s
                property int fallDuration: 10500 + (index * 733) % 6500
                property real initialY: -32 * root.s + phase * (root.height + 64 * root.s)

                width: (2.1 + (index % 4) * 0.55) * root.s
                height: width
                radius: width / 2
                color: "#edf2f5"
                opacity: 0.28 + (index % 3) * 0.08
                x: baseX + Math.sin((y / Math.max(1, root.height)) * 5.3 + phase * 7) * drift

                SequentialAnimation on y {
                    running: true
                    loops: Animation.Infinite

                    NumberAnimation {
                        from: nearFlake.initialY
                        to: root.height + 38 * root.s
                        duration: Math.max(800, nearFlake.fallDuration * (1 - nearFlake.phase))
                        easing.type: Easing.Linear
                    }

                    PropertyAction {
                        value: -38 * root.s
                    }

                    NumberAnimation {
                        to: root.height + 38 * root.s
                        duration: nearFlake.fallDuration
                        easing.type: Easing.Linear
                    }

                }

            }

        }

    }

    Column {
        id: clockBlock

        x: 66 * root.s
        y: 58 * root.s
        spacing: 0
        opacity: root.reveal

        Text {
            id: clock

            text: Qt.formatTime(new Date(), "HH:mm")
            color: root.paper
            font.family: "Noto Sans"
            font.pixelSize: 62 * root.s
            font.weight: Font.Light
            font.letterSpacing: 2 * root.s

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm")
            }

        }

        Text {
            text: Qt.formatDate(new Date(), "dddd  ·  dd.MM.yyyy").toUpperCase()
            color: root.quiet
            font.family: "Noto Sans"
            font.pixelSize: 11 * root.s
            font.letterSpacing: 3.4 * root.s
        }

    }

    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 42 * root.s
        anchors.rightMargin: 48 * root.s
        spacing: 20 * root.s
        opacity: root.reveal

        TextButton {
            label: sessionHelper.currentItem && sessionHelper.currentItem.sessionName ? sessionHelper.currentItem.sessionName.toUpperCase() : "SESSION"
            onTriggered: root.cycleSession()
        }

        TextButton {
            label: root.musicMuted ? "SOUND OFF" : "SOUND ON"
            visible: greeterMusic.count > 0
            onTriggered: {
                root.musicMuted = !root.musicMuted;
                password.forceActiveFocus();
            }
        }

        TextButton {
            label: "VOL −"
            visible: greeterMusic.count > 0
            onTriggered: root.adjustVolume(-0.08)
        }

        TextButton {
            label: Math.round(root.musicLevel * 100) + "%"
            visible: greeterMusic.count > 0
            onTriggered: {
                root.musicMuted = false;
                password.forceActiveFocus();
            }
        }

        TextButton {
            label: "VOL +"
            visible: greeterMusic.count > 0
            onTriggered: root.adjustVolume(0.08)
        }

        TextButton {
            label: "RESTART"
            onTriggered: sddm.reboot()
        }

        TextButton {
            label: "POWER OFF"
            onTriggered: sddm.powerOff()
        }

    }

    Rectangle {
        id: loginCard

        width: 390 * root.s
        height: 338 * root.s
        x: 66 * root.s
        y: root.height - height - (55 + 21 * root.reveal) * root.s
        color: root.authenticating ? "#e3121820" : root.panel
        border.color: root.authenticating ? root.steel : "#663e4852"
        border.width: 1
        opacity: root.reveal
        clip: true

        Rectangle {
            width: 104 * root.s
            height: parent.height
            x: -width + (parent.width + width) * root.authSweep
            visible: root.authenticating
            opacity: 0.16

            gradient: Gradient {
                orientation: Gradient.Horizontal

                GradientStop {
                    position: 0
                    color: "#00788d9a"
                }

                GradientStop {
                    position: 0.5
                    color: "#8f788d9a"
                }

                GradientStop {
                    position: 1
                    color: "#00788d9a"
                }

            }

        }

        Rectangle {
            width: 2 * root.s
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            color: root.steel
            opacity: 0.72
        }

        Column {
            anchors.fill: parent
            anchors.leftMargin: 34 * root.s
            anchors.rightMargin: 34 * root.s
            anchors.topMargin: 31 * root.s
            anchors.bottomMargin: 28 * root.s
            spacing: 20 * root.s

            Text {
                text: "SIGNAL / ASH"
                color: root.steelBright
                font.family: "Noto Sans"
                font.pixelSize: 10 * root.s
                font.weight: Font.DemiBold
                font.letterSpacing: 3.2 * root.s
            }

            Item {
                width: parent.width
                height: 50 * root.s

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: userHelper.currentItem && userHelper.currentItem.displayName ? userHelper.currentItem.displayName.toUpperCase() : (userModel.lastUser || "USER").toUpperCase()
                    color: userMouse.containsMouse ? root.paper : "#c6cdd4"
                    font.family: "Noto Sans"
                    font.pixelSize: 22 * root.s
                    font.weight: Font.Medium
                    font.letterSpacing: 2.4 * root.s

                    Behavior on color {
                        ColorAnimation {
                            duration: 160
                        }

                    }

                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "NEXT  ›"
                    color: root.quiet
                    font.family: "Noto Sans"
                    font.pixelSize: 9 * root.s
                    font.letterSpacing: 1.6 * root.s
                    opacity: root.userCount() > 1 ? 1 : 0
                }

                MouseArea {
                    id: userMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: root.userCount() > 1
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.cycleUser()
                }

            }

            Item {
                width: parent.width
                height: 54 * root.s

                Rectangle {
                    anchors.fill: parent
                    color: "#141b22"
                    opacity: password.activeFocus ? 0.42 + root.typingFlash : 0.14
                    border.color: password.activeFocus ? "#43515d" : "#28313a"
                    border.width: 1

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }

                    }

                    Behavior on border.color {
                        ColorAnimation {
                            duration: 180
                        }

                    }

                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: root.hairline
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    width: password.activeFocus ? parent.width : 0
                    height: 2 * root.s
                    color: root.steel

                    Behavior on width {
                        NumberAnimation {
                            duration: 260
                            easing.type: Easing.OutCubic
                        }

                    }

                }

                TextInput {
                    id: password

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 12 * root.s
                    anchors.rightMargin: 12 * root.s
                    anchors.topMargin: 11 * root.s
                    color: root.paper
                    font.family: "Noto Sans"
                    font.pixelSize: 17 * root.s
                    font.letterSpacing: 5 * root.s
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    selectionColor: root.steel
                    focus: true
                    enabled: !root.authenticating
                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12 * root.s
                    y: (password.activeFocus || password.text.length > 0) ? 5 * root.s : (parent.height - height) / 2
                    text: "PASSWORD"
                    color: password.activeFocus ? root.steelBright : root.quiet
                    opacity: password.text.length > 0 ? 0.78 : 0.72
                    font.family: "Noto Sans"
                    font.pixelSize: (password.activeFocus || password.text.length > 0) ? 8 * root.s : 11 * root.s
                    font.letterSpacing: 2.6 * root.s

                    Behavior on y {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }

                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 180
                        }

                    }

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }

                    }

                }

            }

            Item {
                width: parent.width
                height: 42 * root.s

                Rectangle {
                    anchors.fill: parent
                    color: loginMouse.containsMouse ? "#24303a" : "#182028"
                    border.color: loginMouse.containsMouse ? root.steelBright : root.steel
                    border.width: 1

                    Behavior on color {
                        ColorAnimation {
                            duration: 160
                        }

                    }

                }

                Rectangle {
                    id: busyLine

                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    height: 2 * root.s
                    width: root.authenticating ? parent.width : 0
                    color: root.steelBright

                    Behavior on width {
                        NumberAnimation {
                            duration: 900
                            easing.type: Easing.InOutQuad
                        }

                    }

                }

                Text {
                    anchors.centerIn: parent
                    text: root.authenticating ? "CONNECTING" : "ENTER"
                    color: root.paper
                    font.family: "Noto Sans"
                    font.pixelSize: 10 * root.s
                    font.weight: Font.DemiBold
                    font.letterSpacing: 3.6 * root.s
                }

                MouseArea {
                    id: loginMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !root.authenticating
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.doLogin()
                }

            }

            Text {
                width: parent.width
                text: root.statusMessage
                color: root.statusMessage === "ACCESS DENIED" ? "#a6afb7" : root.quiet
                font.family: "Noto Sans"
                font.pixelSize: 9 * root.s
                font.letterSpacing: 2 * root.s
                horizontalAlignment: Text.AlignHCenter
                opacity: text.length > 0 ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                    }

                }

            }

        }

        Behavior on color {
            ColorAnimation {
                duration: 240
            }

        }

        Behavior on border.color {
            ColorAnimation {
                duration: 240
            }

        }

    }

    Item {
        id: authPortrait

        width: 96 * root.s
        height: 96 * root.s
        x: loginCard.x + loginCard.width + 18 * root.s
        y: loginCard.y + 72 * root.s
        opacity: root.authenticating ? root.reveal : 0
        scale: root.authenticating ? 1 : 0.78

        Rectangle {
            anchors.fill: parent
            color: "#e20b1016"
            border.color: root.steel
            border.width: 1

            Image {
                anchors.fill: parent
                anchors.margins: 5 * root.s
                source: "avatar.png"
                fillMode: Image.PreserveAspectCrop
                smooth: true
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 2 * root.s
                color: root.steelBright
                opacity: 0.82
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 360
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 520
                easing.type: Easing.OutBack
            }
        }
    }

    Rectangle {
        id: authRail

        x: loginCard.x + 2 * root.s
        y: authPortrait.y + authPortrait.height / 2
        height: 1 * root.s
        width: root.authenticating ? loginCard.width + 18 * root.s : 0
        color: root.steelBright
        opacity: root.authenticating ? 0.7 : 0

        Behavior on width {
            NumberAnimation {
                duration: 680
                easing.type: Easing.InOutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 220
            }
        }
    }

    Item {
        id: sceneSelector

        width: 196 * root.s
        height: 38 * root.s
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24 * root.s
        opacity: selectorHover.hovered ? 0.98 : 0.48 * root.reveal

        Behavior on opacity {
            NumberAnimation {
                duration: 220
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#b80b1016"
            border.color: "#553f4b55"
            border.width: 1
            radius: 4 * root.s
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 13 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "‹"
            color: previousMouse.containsMouse ? root.paper : root.quiet
            font.pixelSize: 18 * root.s

            MouseArea {
                id: previousMouse

                anchors.fill: parent
                anchors.margins: -8 * root.s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.stepScene(-1)
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 12 * root.s

            Repeater {
                model: root.scenes.length

                delegate: Rectangle {
                    required property int index

                    width: index === root.currentScene ? 20 * root.s : 6 * root.s
                    height: 6 * root.s
                    radius: height / 2
                    color: index === root.currentScene ? root.steelBright : root.quiet

                    Behavior on width {
                        NumberAnimation {
                            duration: 260
                            easing.type: Easing.OutCubic
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5 * root.s
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.switchScene(index)
                    }
                }
            }
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 13 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "›"
            color: nextMouse.containsMouse ? root.paper : root.quiet
            font.pixelSize: 18 * root.s

            MouseArea {
                id: nextMouse

                anchors.fill: parent
                anchors.margins: -8 * root.s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.stepScene(1)
            }
        }

        HoverHandler {
            id: selectorHover
        }
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 34 * root.s
        anchors.bottomMargin: 26 * root.s
        text: "WINTER TRANSMISSION  /  PLASMA"
        color: root.quiet
        opacity: 0.62 * root.reveal
        font.family: "Noto Sans"
        font.pixelSize: 8 * root.s
        font.letterSpacing: 2.4 * root.s
    }

    Connections {
        function onLoginFailed() {
            root.authenticating = false;
            root.statusMessage = "ACCESS DENIED";
            password.text = "";
            password.forceActiveFocus();
            rejectAnimation.restart();
        }

        target: sddm
    }

    Connections {
        function onTextChanged() {
            if (password.activeFocus && password.text.length > 0)
                typingAnimation.restart();

        }

        target: password
    }

    Timer {
        id: loginDelay

        interval: 620
        repeat: false
        onTriggered: root.sendLogin()
    }

    NumberAnimation {
        target: root
        property: "authSweep"
        from: 0
        to: 1
        duration: 1100
        loops: Animation.Infinite
        running: root.authenticating
        easing.type: Easing.InOutSine
    }

    SequentialAnimation {
        id: typingAnimation

        NumberAnimation {
            target: root
            property: "typingFlash"
            to: 0.2
            duration: 70
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "typingFlash"
            to: 0
            duration: 260
            easing.type: Easing.OutCubic
        }

    }

    SequentialAnimation {
        id: rejectAnimation

        NumberAnimation {
            target: loginCard
            property: "x"
            to: 58 * root.s
            duration: 55
        }

        NumberAnimation {
            target: loginCard
            property: "x"
            to: 74 * root.s
            duration: 70
        }

        NumberAnimation {
            target: loginCard
            property: "x"
            to: 66 * root.s
            duration: 80
        }

    }

    NumberAnimation {
        id: entrance

        target: root
        property: "reveal"
        from: 0
        to: 1
        duration: 1100
        easing.type: Easing.OutCubic
    }

    Timer {
        id: focusTimer

        interval: 320
        repeat: false
        onTriggered: password.forceActiveFocus()
    }

    component TextButton: Item {
        id: buttonRoot

        required property string label

        signal triggered()

        width: buttonLabel.implicitWidth
        height: 28 * root.s

        Text {
            id: buttonLabel

            anchors.centerIn: parent
            text: buttonRoot.label
            color: buttonMouse.containsMouse ? root.paper : root.quiet
            font.family: "Noto Sans"
            font.pixelSize: 9 * root.s
            font.letterSpacing: 2 * root.s

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }

            }

        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: buttonMouse.containsMouse ? parent.width : 0
            height: 1
            color: root.steel

            Behavior on width {
                NumberAnimation {
                    duration: 170
                    easing.type: Easing.OutCubic
                }

            }

        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: buttonRoot.triggered()
        }

    }

}
