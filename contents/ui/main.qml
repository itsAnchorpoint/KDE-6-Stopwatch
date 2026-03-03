import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.1 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.kirigami 2.20 as Kirigami

PlasmoidItem {
    id: root
    
    property int elapsedTime: 0
    property bool isRunning: false
    property int savedTime: plasmoid.configuration.savedElapsedTime || 0
    property var startTime: null
    
    function saveState() {
        var timeToSave = (root.isRunning && root.startTime !== null) ? (root.savedTime + Math.floor((new Date() - root.startTime) / 1000)) : root.savedTime
        plasmoid.configuration.savedElapsedTime = timeToSave
        plasmoid.configuration.wasRunning = root.isRunning
    }

    function loadState() {
        root.savedTime = plasmoid.configuration.savedElapsedTime || 0
        root.elapsedTime = root.savedTime
        if (plasmoid.configuration.wasRunning) {
            root.isRunning = true
            root.startTime = new Date()
        }
    }
    
    function parseIntervals(intervalString) {
        var arr = []
        if (intervalString) {
            var parts = intervalString.split(",")
            for (var i = 0; i < parts.length; i++) {
                var val = parseInt(parts[i])
                if (!isNaN(val) && val > 0) {
                    arr.push(val)
                }
            }
        }
        if (arr.length === 0) {
            arr = [300, 900, 1800, 3600]
        }
        return arr
    }
    
    function formatIntervalLabel(seconds) {
        var hours = Math.floor(seconds / 3600)
        var minutes = Math.floor((seconds % 3600) / 60)
        var secs = seconds % 60
        
        if (hours > 0) {
            return hours + " " + i18n("hour") + (minutes > 0 ? " " + minutes + " " + i18n("min") : "") + (secs > 0 ? " " + secs + " " + i18n("sec") : "")
        } else if (minutes > 0) {
            return minutes + " " + i18n("min") + (secs > 0 ? " " + secs + " " + i18n("sec") : "")
        } else {
            return secs + " " + i18n("sec")
        }
    }
    
    property var addIntervals: parseIntervals(plasmoid.configuration.addIntervals || "300,900,1800,3600")
    property var subtractIntervals: parseIntervals(plasmoid.configuration.subtractIntervals || "300,900,1800,3600")
    
    function stringToColor(str, defaultValue) {
        if (!str || str === "") return Qt.color(defaultValue)
        try {
            return Qt.color(str)
        } catch (e) {
            return Qt.color(defaultValue)
        }
    }
    
    property color stoppedColor: stringToColor(plasmoid.configuration.stoppedColor, "#36393f")
    property color runningColor: stringToColor(plasmoid.configuration.runningColor, "#079714")
    property color pausedColor: stringToColor(plasmoid.configuration.pausedColor, "#ab7b04")
    property int borderRadius: plasmoid.configuration.borderRadius || 16
    property int fontSize: plasmoid.configuration.fontSize || 12
    property string fontFamily: plasmoid.configuration.fontFamily || ""
    property int fontWeight: plasmoid.configuration.fontWeight || Font.Normal
    property int blockHeight: plasmoid.configuration.height || 27
    
    Timer {
        id: timer
        interval: 100
        repeat: true
        running: root.isRunning && root.startTime !== null
        onTriggered: {
            var now = new Date()
            var diff = Math.floor((now - root.startTime) / 1000)
            root.elapsedTime = root.savedTime + diff
        }
    }
    
    Timer {
        id: saveTimer
        interval: 3000
        repeat: true
        running: root.isRunning
        onTriggered: {
            saveState()
        }
    }
    
    function formatTime(seconds) {
        var hours = Math.floor(seconds / 3600)
        var minutes = Math.floor((seconds % 3600) / 60)
        var secs = seconds % 60
        
        if (hours > 0) {
            return String(hundreds(hours)) + ":" + 
                   String(tens(minutes)) + ":" + 
                   String(tens(secs))
        } else {
            return String(tens(minutes)) + ":" + 
                   String(tens(secs))
        }
    }
    
    function hundreds(n) {
        if (n < 10) return "0" + n
        if (n < 100) return "0" + n
        return n
    }
    
    function tens(n) {
        if (n < 10) return "0" + n
        return n
    }
    
    function start() {
        if (!root.isRunning) {
            root.startTime = new Date()
            root.isRunning = true
            saveState()
        }
    }
    
    function pause() {
        if (root.isRunning && root.startTime !== null) {
            var now = new Date()
            var diff = Math.floor((now - root.startTime) / 1000)
            root.savedTime = root.savedTime + diff
            root.elapsedTime = root.savedTime
            root.isRunning = false
            saveState()
        }
    }
    
    function reset() {
        root.isRunning = false
        root.elapsedTime = 0
        root.savedTime = 0
        saveState()
    }
    
    function addTime(seconds) {
        if (root.isRunning) {
            var now = new Date()
            var diff = Math.floor((now - root.startTime) / 1000)
            root.savedTime = root.savedTime + diff + seconds
            root.startTime = new Date()
        } else {
            root.elapsedTime += seconds
            root.savedTime = root.elapsedTime
        }
        saveState()
    }
    
    function subtractTime(seconds) {
        if (root.isRunning) {
            var now = new Date()
            var diff = Math.floor((now - root.startTime) / 1000)
            var currentTime = root.savedTime + diff
            var newTime = Math.max(0, currentTime - seconds)
            root.savedTime = newTime
            root.startTime = new Date()
        } else {
            var newTime = Math.max(0, root.elapsedTime - seconds)
            root.elapsedTime = newTime
            root.savedTime = newTime
        }
        saveState()
    }
    
    preferredRepresentation: compactRepresentation
    
    TextMetrics {
        id: maxTimeMetricsWithoutHours
        font {
            pixelSize: root.fontSize > 0 ? root.fontSize : Kirigami.Theme.defaultFont.pixelSize
            family: root.fontFamily || Kirigami.Theme.defaultFont.family
            weight: root.fontWeight
        }
        text: "99:59"
    }
    
    TextMetrics {
        id: maxTimeMetricsWithHours
        font {
            pixelSize: root.fontSize > 0 ? root.fontSize : Kirigami.Theme.defaultFont.pixelSize
            family: root.fontFamily || Kirigami.Theme.defaultFont.family
            weight: root.fontWeight
        }
        text: "99:59:59"
    }
    
    TextMetrics {
        id: currentTimeMetrics
        font {
            pixelSize: root.fontSize > 0 ? root.fontSize : Kirigami.Theme.defaultFont.pixelSize
            family: root.fontFamily || Kirigami.Theme.defaultFont.family
            weight: root.fontWeight
        }
        text: formatTime(root.elapsedTime)
    }
    
    compactRepresentation: Item {
        id: compactItem
        
        property int fontHeight: root.fontSize > 0 ? root.fontSize : Kirigami.Theme.defaultFont.pixelSize
        property int calculatedHeight: root.blockHeight > 0 ? root.blockHeight : (fontHeight + 8)
        property int minWidthWithoutHours: maxTimeMetricsWithoutHours.width + Kirigami.Units.smallSpacing * 2 + 12
        property int minWidthWithHours: maxTimeMetricsWithHours.width + Kirigami.Units.smallSpacing * 2 + 12
        property bool hasHours: root.elapsedTime >= 3600
        property int minWidth: hasHours ? minWidthWithHours : minWidthWithoutHours
        property int calculatedWidth: Math.max(currentTimeMetrics.width + Kirigami.Units.smallSpacing * 2, minWidth)
        
        Layout.preferredWidth: calculatedWidth
        Layout.minimumWidth: minWidth
        Layout.fillHeight: false
        Layout.alignment: Qt.AlignVCenter
        
        property int finalHeight: {
            var panelH = compactItem.parent && compactItem.parent.height > 0 ? compactItem.parent.height : Infinity
            var h = calculatedHeight
            if (panelH !== Infinity && h > panelH) {
                h = panelH
            }
            return h
        }
        
        Layout.preferredHeight: finalHeight
        Layout.minimumHeight: finalHeight
        Layout.maximumHeight: finalHeight
        
        implicitHeight: finalHeight
        implicitWidth: calculatedWidth
        width: calculatedWidth
        
        Rectangle {
            id: backgroundRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            height: finalHeight
            width: calculatedWidth
            radius: root.borderRadius
            color: root.isRunning ? root.runningColor : (root.elapsedTime > 0 ? root.pausedColor : root.stoppedColor)
        }
        
        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: {
                if (root.isRunning) {
                    return i18n("Status: Running")
                } else if (root.elapsedTime > 0) {
                    return i18n("Status: Paused")
                } else {
                    return i18n("Status: Stopped")
                }
            }
            subText: formatTime(root.elapsedTime)
            active: true
        }
        
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: function(mouse) {
                if (mouse.button === Qt.LeftButton) {
                    if (root.isRunning) {
                        root.pause()
                    } else {
                        root.start()
                    }
                }
            }
        }
        
        PlasmaComponents3.Label {
            anchors.centerIn: backgroundRect
            text: formatTime(root.elapsedTime)
            font.pixelSize: root.fontSize > 0 ? root.fontSize : Kirigami.Theme.defaultFont.pixelSize
            font.family: root.fontFamily || Kirigami.Theme.defaultFont.family
            font.weight: root.fontWeight
            color: Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
    
    fullRepresentation: ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: Kirigami.Units.gridUnit * 15
        
        PlasmaComponents3.Label {
            id: fullTimeLabel
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: formatTime(root.elapsedTime)
            font.pixelSize: root.fontSize > 0 ? root.fontSize * 2 : Kirigami.Theme.defaultFont.pixelSize * 2
            font.family: root.fontFamily || Kirigami.Theme.defaultFont.family
            font.weight: root.fontWeight
        }
        
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            
            PlasmaComponents3.Button {
                text: root.isRunning ? i18n("Pause") : i18n("Start")
                onClicked: {
                    if (root.isRunning) {
                        root.pause()
                    } else {
                        root.start()
                    }
                }
            }
            
            PlasmaComponents3.Button {
                text: i18n("Reset")
                onClicked: root.reset()
            }
        }
    }
    
    Component {
        id: actionComponent
        PlasmaCore.Action {}
    }
    
    function createAction(text, callback) {
        var action = actionComponent.createObject(root)
        action.text = text
        action.triggered.connect(function() {
            callback()
        })
        return action
    }
    
    function createSeparator() {
        var action = actionComponent.createObject(root)
        action.isSeparator = true
        return action
    }
    
    function updateContextualActions() {
        var actions = []
        
        actions.push(createAction(root.isRunning ? i18n("Pause") : i18n("Start"), function() {
            if (root.isRunning) {
                root.pause()
            } else {
                root.start()
            }
        }))
        
        actions.push(createAction(i18n("Reset"), function() {
            root.reset()
        }))
        
        actions.push(createSeparator())
        
        for (var i = 0; i < addIntervals.length; i++) {
            var interval = addIntervals[i]
            actions.push(createAction("+" + formatIntervalLabel(interval), function(seconds) {
                return function() { root.addTime(seconds) }
            }(interval)))
        }
        
        actions.push(createSeparator())
        
        for (var j = 0; j < subtractIntervals.length; j++) {
            var subInterval = subtractIntervals[j]
            actions.push(createAction("-" + formatIntervalLabel(subInterval), function(seconds) {
                return function() { root.subtractTime(seconds) }
            }(subInterval)))
        }
        
        return actions
    }
    
    Connections {
        target: plasmoid.configuration
        function onAddIntervalsChanged() {
            addIntervals = parseIntervals(plasmoid.configuration.addIntervals || "300,900,1800,3600")
            Plasmoid.contextualActions = updateContextualActions()
        }
        function onSubtractIntervalsChanged() {
            subtractIntervals = parseIntervals(plasmoid.configuration.subtractIntervals || "300,900,1800,3600")
            Plasmoid.contextualActions = updateContextualActions()
        }
    }
    
    onIsRunningChanged: {
        Plasmoid.contextualActions = updateContextualActions()
    }
    
    Component.onCompleted: {
        loadState()
        Plasmoid.contextualActions = updateContextualActions()
    }
}
